#!/usr/bin/env ruby

require_relative '../lib/space_traders'

# Integration test that validates route prediction accuracy
# Runs 500 randomized journeys and reports distance error statistics

class RouteAccuracyTester
  PLANET_DATA = [
    { name: "Mercury", radius: 57_900_000, angular_velocity: 0.0000008 },
    { name: "Venus", radius: 108_200_000, angular_velocity: 0.00000032 },
    { name: "Earth", radius: 149_600_000, angular_velocity: 0.0000002 },
    { name: "Mars", radius: 227_900_000, angular_velocity: 0.00000011 },
    { name: "Jupiter", radius: 778_500_000, angular_velocity: 0.000000017 },
    { name: "Saturn", radius: 1_434_000_000, angular_velocity: 0.0000000068 }
  ]

  def initialize(num_tests: 500)
    @num_tests = num_tests
    @misses = []
    @travel_times = []  # Track travel times in days
    @iterations = []    # Track convergence iterations

    # Disable SQL logging for cleaner output
    SpaceTraders::Database.connection.loggers = []

    setup_game_world
  end

  def setup_game_world
    # Use a unique identifier for this test run to avoid conflicts
    @test_id = Time.now.to_i

    # Create game state
    @game_state = SpaceTraders::Models::GameState.create(
      current_tick: 0,
      tick_rate: 1.0,
      status: "running"
    )

    # Create star system
    @star_system = SpaceTraders::Models::StarSystem.create(
      name: "Sol_#{@test_id}"
    )

    @sun = SpaceTraders::Models::CelestialObject.create(
      star_system_id: @star_system.id,
      name: "Sun_#{@test_id}",
      type: "star",
      orbital_radius: 0,
      orbital_angle: 0.0,
      angular_velocity: 0.0
    )

    # Create planets with randomized starting angles
    @planets = PLANET_DATA.map do |data|
      angle = rand * 2 * Math::PI

      SpaceTraders::Models::CelestialObject.create(
        star_system_id: @star_system.id,
        parent_id: @sun.id,
        name: "#{data[:name]}_#{@test_id}",
        type: "planet",
        orbital_radius: data[:radius],
        orbital_angle: angle,
        angular_velocity: data[:angular_velocity]
      )
    end

    # Create player and ship
    @player = SpaceTraders::Models::Player.create(
      username: "test_pilot_#{@test_id}",
      credits: 1_000_000
    )

    @ship = SpaceTraders::Models::Ship.create(
      name: "Scout_#{@test_id}",
      ship_class: "Scout",
      base_mass: 5000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 50.0,
      engine_slots: 1,
      max_hull_health: 100.0,
      base_price: 10000
    )

    @player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: @player.id,
      ship_id: @ship.id,
      name: "Accuracy_Tester_#{@test_id}",
      current_location_id: @planets.first.id,
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100000.0
    )

    # Create initial engine (will be replaced per test)
    @engine = SpaceTraders::Models::Engine.create(
      name: "Engine_#{@test_id}",
      thrust: 50000.0,  # N (will vary per test)
      efficiency: 0.8,
      mass: 500.0,
      base_price: 5000.0
    )

    @equipment = SpaceTraders::Models::PlayerShipEquipment.create(
      player_ship_id: @player_ship.id,
      slot_type: "engine",
      slot_number: 1,
      equipment_type: "Engine",
      equipment_id: @engine.id
    )
  end

  def run_tests
    puts "Starting route accuracy test with #{@num_tests} random journeys..."
    puts "Planets: #{@planets.map(&:name).join(', ')}"
    puts "-" * 80
    puts

    @num_tests.times do |i|
      run_single_test(i + 1)
    end

    report_statistics
  end

  def run_single_test(test_num)
    # Pick two different random planets
    origin = @planets.sample
    destination = @planets.sample
    while destination.id == origin.id
      destination = @planets.sample
    end

    # Randomize engine thrust to get varying journey times (including very long ones > 200 days)
    # Use logarithmic distribution: 10^(2.5 to 5.0) = 316 N to 100,000 N
    # Lower thrust = longer journeys
    log_thrust = 2.5 + rand * 2.5
    thrust = 10 ** log_thrust
    @engine.update(thrust: thrust)

    # Position ship at origin
    @player_ship.update(
      current_location_id: origin.id,
      state: "orbiting"
    )

    # Calculate route
    current_tick = @game_state.current_tick

    begin
      result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
        player_ship: @player_ship,
        destination: destination,
        current_tick: current_tick,
        coast_distance: 0
      )

      unless result.converged
        puts "  [WARN] Test #{test_num}: #{origin.name} → #{destination.name} did not converge"
        return
      end

      # Get predicted final position
      predicted_x = result.end_position[:x]
      predicted_y = result.end_position[:y]

      # Fast-forward to predicted arrival time
      # Convert travel time (seconds) to ticks (assuming 1 tick = 1 second based on tick_rate)
      total_ticks = (result.travel_plan.total_time / @game_state.tick_rate).round
      arrival_tick = current_tick + total_ticks

      # Calculate destination's actual position at arrival time
      ticks_elapsed = arrival_tick - current_tick
      new_angle = (destination.orbital_angle + destination.angular_velocity * ticks_elapsed) % (2 * Math::PI)

      # Calculate actual position at arrival (without updating the database)
      actual_x = (destination.orbital_radius * Math.cos(new_angle)).round
      actual_y = (destination.orbital_radius * Math.sin(new_angle)).round

      # Calculate miss distance
      dx = actual_x - predicted_x
      dy = actual_y - predicted_y
      miss_distance = Math.sqrt(dx * dx + dy * dy)

      travel_days = result.travel_plan.total_time / 86_400.0

      @misses << miss_distance
      @travel_times << travel_days
      @iterations << result.iterations

      if test_num % 50 == 0
        puts "  Test #{test_num}: #{origin.name} → #{destination.name}"
        puts "    Thrust: #{thrust.round(0)} N"
        puts "    Travel time: #{travel_days.round(2)} days"
        puts "    Miss distance: #{(miss_distance / 1000.0).round(2)} km"
        puts "    Convergence: #{result.iterations} iterations"
      end

    rescue => e
      puts "  [ERROR] Test #{test_num}: #{origin.name} → #{destination.name} - #{e.message}"
    end

    # Advance game state slightly for next test to vary orbital positions
    @game_state.update(current_tick: @game_state.current_tick + 1000)
    @planets.each { |p| p.update_orbital_position!(1000) }
  end

  def report_statistics
    return if @misses.empty?

    sorted_misses = @misses.sort
    sorted_times = @travel_times.sort
    sorted_iterations = @iterations.sort
    count = sorted_misses.length

    miss_p50 = percentile(sorted_misses, 50)
    miss_p75 = percentile(sorted_misses, 75)
    miss_p95 = percentile(sorted_misses, 95)
    miss_p99 = percentile(sorted_misses, 99)
    miss_max = sorted_misses.last
    miss_min = sorted_misses.first
    miss_mean = sorted_misses.sum / count.to_f

    time_p50 = percentile(sorted_times, 50)
    time_p75 = percentile(sorted_times, 75)
    time_p95 = percentile(sorted_times, 95)
    time_p99 = percentile(sorted_times, 99)
    time_max = sorted_times.last
    time_min = sorted_times.first
    time_mean = sorted_times.sum / count.to_f

    iter_p50 = percentile(sorted_iterations, 50)
    iter_p75 = percentile(sorted_iterations, 75)
    iter_p95 = percentile(sorted_iterations, 95)
    iter_p99 = percentile(sorted_iterations, 99)
    iter_max = sorted_iterations.last
    iter_min = sorted_iterations.first
    iter_mean = sorted_iterations.sum / count.to_f

    puts
    puts "=" * 80
    puts "ROUTE ACCURACY TEST RESULTS"
    puts "=" * 80
    puts "Total tests: #{count}"
    puts
    puts "Travel Time Statistics (days):"
    puts "  Min:  #{time_min.round(2)}"
    puts "  Mean: #{time_mean.round(2)}"
    puts "  P50:  #{time_p50.round(2)}"
    puts "  P75:  #{time_p75.round(2)}"
    puts "  P95:  #{time_p95.round(2)}"
    puts "  P99:  #{time_p99.round(2)}"
    puts "  Max:  #{time_max.round(2)}"
    puts
    puts "Convergence Iteration Statistics:"
    puts "  Min:  #{iter_min}"
    puts "  Mean: #{iter_mean.round(2)}"
    puts "  P50:  #{iter_p50.round(1)}"
    puts "  P75:  #{iter_p75.round(1)}"
    puts "  P95:  #{iter_p95.round(1)}"
    puts "  P99:  #{iter_p99.round(1)}"
    puts "  Max:  #{iter_max}"
    puts
    puts "Miss Distance Statistics (meters):"
    puts "  Min:  #{format_distance(miss_min)}"
    puts "  Mean: #{format_distance(miss_mean)}"
    puts "  P50:  #{format_distance(miss_p50)}"
    puts "  P75:  #{format_distance(miss_p75)}"
    puts "  P95:  #{format_distance(miss_p95)}"
    puts "  P99:  #{format_distance(miss_p99)}"
    puts "  Max:  #{format_distance(miss_max)}"
    puts
    puts "Miss Distance Statistics (kilometers):"
    puts "  Min:  #{format_distance_km(miss_min)}"
    puts "  Mean: #{format_distance_km(miss_mean)}"
    puts "  P50:  #{format_distance_km(miss_p50)}"
    puts "  P75:  #{format_distance_km(miss_p75)}"
    puts "  P95:  #{format_distance_km(miss_p95)}"
    puts "  P99:  #{format_distance_km(miss_p99)}"
    puts "  Max:  #{format_distance_km(miss_max)}"
    puts "=" * 80
  end

  private

  def percentile(sorted_array, percentile)
    return nil if sorted_array.empty?

    k = (percentile / 100.0) * (sorted_array.length - 1)
    f = k.floor
    c = k.ceil

    if f == c
      sorted_array[k.to_i]
    else
      # Linear interpolation between values
      sorted_array[f] + (sorted_array[c] - sorted_array[f]) * (k - f)
    end
  end

  def format_distance(meters)
    "#{meters.round(2)} m"
  end

  def format_distance_km(meters)
    "#{(meters / 1000.0).round(2)} km"
  end
end

# Run the test
if __FILE__ == $0
  tester = RouteAccuracyTester.new(num_tests: 500)
  tester.run_tests
end
