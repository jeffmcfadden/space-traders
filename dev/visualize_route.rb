#!/usr/bin/env ruby

require "bundler/setup"

# Disable SQL logging for cleaner output
require "logger"
DB_LOGGER = Logger.new(nil)
ENV["SEQUEL_LOGGER"] = "false"

require_relative "../lib/space_traders"
SpaceTraders::Database.connection.loggers = []

# Dev tool to visualize a route from Earth to Mars
class RouteVisualizer
  EARTH_ORBITAL_RADIUS = 149_600_000  # km
  MARS_ORBITAL_RADIUS = 227_900_000   # km
  SVG_SIZE = 1000
  MARGIN = 50

  def initialize
    @output_file = "route_visualization_#{Time.now.to_i}.svg"
    setup_database_data
  end

  def setup_database_data
    # Clean up any existing data first
    cleanup

    # Create game state
    @game_state = SpaceTraders::Models::GameState.create(
      current_tick: 0,
      tick_rate: 1.0,
      status: "running"
    )

    # Create player
    @player = SpaceTraders::Models::Player.create(
      username: "dev_visualizer",
      credits: 1_000_000.0
    )

    # Create star system
    @star_system = SpaceTraders::Models::StarSystem.create(name: "Sol")

    # Create Sun at origin
    @sun = SpaceTraders::Models::CelestialObject.create(
      star_system_id: @star_system.id,
      name: "Sun",
      type: "star",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )

    # Create Earth with random angle
    earth_angle = rand * 2 * Math::PI
    @earth = SpaceTraders::Models::CelestialObject.create(
      star_system_id: @star_system.id,
      parent_id: @sun.id,
      name: "Earth",
      type: "planet",
      orbital_radius: EARTH_ORBITAL_RADIUS,
      orbital_angle: earth_angle,
      angular_velocity: 0.0000002  # rad/s
    )

    # Create Mars with random angle
    mars_angle = rand * 2 * Math::PI
    @mars = SpaceTraders::Models::CelestialObject.create(
      star_system_id: @star_system.id,
      parent_id: @sun.id,
      name: "Mars",
      type: "planet",
      orbital_radius: MARS_ORBITAL_RADIUS,
      orbital_angle: mars_angle,
      angular_velocity: 0.0000001  # rad/s
    )

    # Create ship class
    @ship_class = SpaceTraders::Models::Ship.create(
      name: "Scout",
      ship_class: "scout",
      base_mass: 5000.0,
      max_acceleration: 10.0,  # km/s²
      cargo_capacity_mass: 1000.0,
      cargo_capacity_volume: 100.0,
      max_hull_health: 100.0,
      base_price: 10000.0
    )

    # Create engine
    @engine = SpaceTraders::Models::Engine.create(
      name: "Ion Drive",
      mass: 500.0,
      thrust: 50000.0,  # N
      efficiency: 0.8,
      base_price: 5000.0
    )

    # Create player ship at Earth
    @player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: @player.id,
      ship_id: @ship_class.id,
      current_location_id: @earth.id,
      name: "Pathfinder",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100000.0
    )

    # Equip engine
    SpaceTraders::Models::PlayerShipEquipment.create(
      player_ship_id: @player_ship.id,
      slot_type: "engine",
      slot_number: 1,
      equipment_type: "Engine",
      equipment_id: @engine.id
    )
  end

  def calculate_route
    puts "Calculating route from Earth to Mars..."
    puts "  Earth position: θ=#{(@earth.orbital_angle * 180 / Math::PI).round(2)}°"
    puts "  Mars position: θ=#{(@mars.orbital_angle * 180 / Math::PI).round(2)}°"

    # Calculate trip using physics module
    result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
      player_ship: @player_ship,
      destination: @mars,
      current_tick: @game_state.current_tick,
      coast_distance: 0
    )

    total_distance = result.travel_plan.acceleration_distance +
                    result.travel_plan.coast_distance +
                    result.travel_plan.deceleration_distance

    puts "  Converged: #{result.converged} after #{result.iterations} iterations"
    puts "  Total ticks: #{result.total_ticks}"
    puts "  Travel time: #{(result.travel_plan.total_time / 86400).round(2)} days"
    puts "  Distance: #{(total_distance / 1_000_000).round(2)} million km"

    @result = result
  end

  def generate_svg
    puts "Generating SVG visualization..."

    # Calculate scale to fit Mars orbit in viewport with margin
    max_radius = MARS_ORBITAL_RADIUS * 1.2
    scale = (SVG_SIZE - 2 * MARGIN) / (2.0 * max_radius)
    center = SVG_SIZE / 2.0

    # Helper to convert km coordinates to SVG coordinates
    def to_svg(x, y, scale, center)
      svg_x = center + (x * scale)
      svg_y = center - (y * scale)  # Flip Y axis
      [svg_x.round(2), svg_y.round(2)]
    end

    svg = []
    svg << '<?xml version="1.0" encoding="UTF-8"?>'
    svg << %(<svg width="#{SVG_SIZE}" height="#{SVG_SIZE}" xmlns="http://www.w3.org/2000/svg">)
    svg << '  <!-- Background -->'
    svg << %{  <rect width="#{SVG_SIZE}" height="#{SVG_SIZE}" fill="#000814"/>}
    svg << ''

    # Draw orbit circles
    svg << '  <!-- Orbit circles -->'
    earth_orbit_r = (EARTH_ORBITAL_RADIUS * scale).round(2)
    mars_orbit_r = (MARS_ORBITAL_RADIUS * scale).round(2)
    svg << %{  <circle cx="#{center}" cy="#{center}" r="#{earth_orbit_r}" fill="none" stroke="#1a1a2e" stroke-width="1" opacity="0.3"/>}
    svg << %{  <circle cx="#{center}" cy="#{center}" r="#{mars_orbit_r}" fill="none" stroke="#1a1a2e" stroke-width="1" opacity="0.3"/>}
    svg << ''

    # Draw Sun
    svg << '  <!-- Sun -->'
    svg << %{  <circle cx="#{center}" cy="#{center}" r="8" fill="#ffd60a" stroke="#ffc300" stroke-width="2"/>}
    svg << ''

    # Get planet positions at start and end
    earth_start = @earth.absolute_position
    earth_start_svg = to_svg(earth_start[:x], earth_start[:y], scale, center)

    mars_start = @mars.absolute_position
    mars_start_svg = to_svg(mars_start[:x], mars_start[:y], scale, center)

    # Calculate end positions (after travel time)
    travel_time = @result.travel_plan.total_time
    earth_end_angle = SpaceTraders::Physics::OrbitalCalculator.update_angle(
      @earth.orbital_angle, @earth.angular_velocity, travel_time
    )
    earth_end_pos = {
      x: (EARTH_ORBITAL_RADIUS * Math.cos(earth_end_angle)).round,
      y: (EARTH_ORBITAL_RADIUS * Math.sin(earth_end_angle)).round
    }
    earth_end_svg = to_svg(earth_end_pos[:x], earth_end_pos[:y], scale, center)

    mars_end_angle = SpaceTraders::Physics::OrbitalCalculator.update_angle(
      @mars.orbital_angle, @mars.angular_velocity, travel_time
    )
    mars_end_pos = {
      x: (MARS_ORBITAL_RADIUS * Math.cos(mars_end_angle)).round,
      y: (MARS_ORBITAL_RADIUS * Math.sin(mars_end_angle)).round
    }
    mars_end_svg = to_svg(mars_end_pos[:x], mars_end_pos[:y], scale, center)

    # Draw Earth positions
    svg << '  <!-- Earth positions -->'
    svg << %{  <circle cx="#{earth_start_svg[0]}" cy="#{earth_start_svg[1]}" r="5" fill="#3a86ff" stroke="#0077b6" stroke-width="2"/>}
    svg << %{  <text x="#{earth_start_svg[0] + 10}" y="#{earth_start_svg[1] + 5}" fill="#3a86ff" font-size="12" font-family="monospace">Earth (start)</text>}
    svg << %{  <circle cx="#{earth_end_svg[0]}" cy="#{earth_end_svg[1]}" r="5" fill="#3a86ff" stroke="#0077b6" stroke-width="1" opacity="0.5"/>}
    svg << %{  <text x="#{earth_end_svg[0] + 10}" y="#{earth_end_svg[1] + 5}" fill="#3a86ff" font-size="10" font-family="monospace" opacity="0.5">Earth (end)</text>}
    svg << ''

    # Draw Mars positions
    svg << '  <!-- Mars positions -->'
    svg << %{  <circle cx="#{mars_start_svg[0]}" cy="#{mars_start_svg[1]}" r="5" fill="#fb5607" stroke="#d62828" stroke-width="1" opacity="0.5"/>}
    svg << %{  <text x="#{mars_start_svg[0] + 10}" y="#{mars_start_svg[1] - 5}" fill="#fb5607" font-size="10" font-family="monospace" opacity="0.5">Mars (start)</text>}
    svg << %{  <circle cx="#{mars_end_svg[0]}" cy="#{mars_end_svg[1]}" r="5" fill="#fb5607" stroke="#d62828" stroke-width="2"/>}
    svg << %{  <text x="#{mars_end_svg[0] + 10}" y="#{mars_end_svg[1] - 5}" fill="#fb5607" font-size="12" font-family="monospace">Mars (end)</text>}
    svg << ''

    # Calculate route waypoints based on the travel plan
    start_pos = @result.start_position
    end_pos = @result.end_position

    # We need to calculate intermediate positions
    # The route goes: start -> accel_end -> coast_end -> end
    # For simplification, we'll interpolate based on distance ratios
    total_distance = @result.travel_plan.acceleration_distance +
                    @result.travel_plan.coast_distance +
                    @result.travel_plan.deceleration_distance

    accel_ratio = @result.travel_plan.acceleration_distance.to_f / total_distance
    coast_ratio = (@result.travel_plan.acceleration_distance + @result.travel_plan.coast_distance).to_f / total_distance

    def interpolate(p1, p2, ratio)
      {
        x: (p1[:x] + (p2[:x] - p1[:x]) * ratio).round,
        y: (p1[:y] + (p2[:y] - p1[:y]) * ratio).round
      }
    end

    accel_end_pos = interpolate(start_pos, end_pos, accel_ratio)
    coast_end_pos = interpolate(start_pos, end_pos, coast_ratio)

    # Draw route path
    svg << '  <!-- Route path -->'
    start_svg = to_svg(start_pos[:x], start_pos[:y], scale, center)
    accel_end_svg = to_svg(accel_end_pos[:x], accel_end_pos[:y], scale, center)
    coast_end_svg = to_svg(coast_end_pos[:x], coast_end_pos[:y], scale, center)
    end_svg = to_svg(end_pos[:x], end_pos[:y], scale, center)

    # Draw route segments
    svg << %{  <line x1="#{start_svg[0]}" y1="#{start_svg[1]}" x2="#{accel_end_svg[0]}" y2="#{accel_end_svg[1]}" stroke="#06ffa5" stroke-width="2" opacity="0.8"/>}
    svg << %{  <line x1="#{accel_end_svg[0]}" y1="#{accel_end_svg[1]}" x2="#{coast_end_svg[0]}" y2="#{coast_end_svg[1]}" stroke="#06ffa5" stroke-width="2" opacity="0.6"/>}
    svg << %{  <line x1="#{coast_end_svg[0]}" y1="#{coast_end_svg[1]}" x2="#{end_svg[0]}" y2="#{end_svg[1]}" stroke="#06ffa5" stroke-width="2" opacity="0.8"/>}
    svg << ''

    # Draw route waypoints
    svg << '  <!-- Route waypoints -->'
    svg << %{  <circle cx="#{start_svg[0]}" cy="#{start_svg[1]}" r="4" fill="#06ffa5" stroke="#00d9ff" stroke-width="1"/>}
    svg << %{  <circle cx="#{accel_end_svg[0]}" cy="#{accel_end_svg[1]}" r="4" fill="#ffbe0b" stroke="#fb5607" stroke-width="1"/>}
    svg << %{  <text x="#{accel_end_svg[0] + 8}" y="#{accel_end_svg[1] - 8}" fill="#ffbe0b" font-size="10" font-family="monospace">Accel end</text>}
    svg << %{  <circle cx="#{coast_end_svg[0]}" cy="#{coast_end_svg[1]}" r="4" fill="#8338ec" stroke="#3a0ca3" stroke-width="1"/>}
    svg << %{  <text x="#{coast_end_svg[0] + 8}" y="#{coast_end_svg[1] - 8}" fill="#8338ec" font-size="10" font-family="monospace">Coast end</text>}
    svg << %{  <circle cx="#{end_svg[0]}" cy="#{end_svg[1]}" r="4" fill="#06ffa5" stroke="#00d9ff" stroke-width="1"/>}
    svg << ''

    # Add legend
    svg << '  <!-- Legend -->'
    legend_x = 20
    legend_y = SVG_SIZE - 120
    svg << %{  <rect x="#{legend_x - 5}" y="#{legend_y - 15}" width="200" height="110" fill="#0a0a0a" stroke="#1a1a2e" stroke-width="1" rx="5"/>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y}" fill="#ffffff" font-size="12" font-weight="bold" font-family="monospace">Journey Stats</text>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y + 20}" fill="#06ffa5" font-size="10" font-family="monospace">Distance: #{(total_distance / 1_000_000).round(1)}M km</text>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y + 35}" fill="#06ffa5" font-size="10" font-family="monospace">Travel: #{(travel_time / 86400).round(1)} days</text>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y + 50}" fill="#06ffa5" font-size="10" font-family="monospace">Fuel: #{@result.travel_plan.fuel_required.round(1)} kg</text>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y + 65}" fill="#06ffa5" font-size="10" font-family="monospace">Max velocity: #{@result.travel_plan.max_velocity.round(1)} km/s</text>}
    svg << %{  <text x="#{legend_x}" y="#{legend_y + 80}" fill="#ffbe0b" font-size="9" font-family="monospace">Converged: #{@result.converged} (#{@result.iterations} iter)</text>}

    svg << '</svg>'

    File.write(@output_file, svg.join("\n"))
    puts "Visualization saved to: #{@output_file}"
  end

  def run
    calculate_route
    generate_svg
  end

  def cleanup
    # Clean up database
    SpaceTraders::Database.connection.tables.each do |table|
      SpaceTraders::Database.connection[table].delete
    end
  end
end

# Run visualization
visualizer = RouteVisualizer.new
begin
  visualizer.run
ensure
  visualizer.cleanup
end
