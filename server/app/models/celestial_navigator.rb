require_relative '../../lib/space_traders/physics/position'

class CelestialNavigator
  # Update all traveling ships for the current game time
  # Called by Universe.tick to advance ship positions
  def self.update_traveling_ships
    game_state = GameState.instance
    current_time = game_state.current_time

    # Find all ships currently traveling
    PlayerShip.where(state: "traveling").find_each do |ship|
      update_ship_position(ship, current_time)
    end
  end

  # Update a single ship's position along its route
  # @param ship [PlayerShip] The ship to update
  # @param current_time [Numeric] Current game time in seconds
  def self.update_ship_position(ship, current_time)
    return unless ship.traveling?

    # Check if ship has arrived
    if ship.arrival_time && current_time >= ship.arrival_time
      arrive_at_destination(ship)
      return
    end

    # Ship is still traveling - position is calculated on-demand via route.position_at_time
    # No need to store intermediate positions in the database
  end

  # Handle ship arrival at destination
  # @param ship [PlayerShip] The ship that has arrived
  def self.arrive_at_destination(ship)
    return unless ship.destination

    Rails.logger.info "Ship #{ship.id} (#{ship.name}) arrived at #{ship.destination.name}"

    # Update ship state
    ship.update!(
      state: "orbiting",
      current_location: ship.destination,
      destination_id: nil,
      arrival_tick: nil
    )

    # Note: We keep the route record for historical purposes
    # It can be used to review past journeys
  end

  # Get current position of a traveling ship
  # @param ship [PlayerShip] The ship
  # @param current_time [Numeric] Current game time in seconds
  # @return [Position, nil] Position object or nil if not traveling
  def self.current_position(ship, current_time)
    return nil unless ship.traveling?

    # Find the active route (most recent)
    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    # Calculate position along route and convert to Position
    pos_hash = route.position_at_time(current_time)
    SpaceTraders::Physics::Position.from_cartesian(x: pos_hash[:x], y: pos_hash[:y])
  end

  # Get current velocity of a traveling ship
  # @param ship [PlayerShip] The ship
  # @param current_time [Numeric] Current game time in seconds
  # @return [Float, nil] Velocity in km/s or nil if not traveling
  def self.current_velocity(ship, current_time)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    # Get velocity in km/s from route
    route.velocity_at_time(current_time)
  end

  # Get current phase of travel
  # @param ship [PlayerShip] The ship
  # @param current_time [Numeric] Current game time in seconds
  # @return [Symbol, nil] Phase (:acceleration, :coast, :deceleration, :complete) or nil
  def self.current_phase(ship, current_time)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    route.phase_at_time(current_time)
  end

  # Get travel progress information
  # @param ship [PlayerShip] The ship
  # @param current_time [Numeric] Current game time in seconds
  # @return [Hash, nil] Progress info or nil if not traveling
  def self.travel_progress(ship, current_time)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    {
      current_time: current_time,
      start_time: route.start_time,
      end_time: route.end_time,
      total_time: route.end_time_offset,
      elapsed_time: current_time - route.start_time,
      remaining_time: route.end_time - current_time,
      progress_percent: ((current_time - route.start_time).to_f / route.end_time_offset * 100).round(2),
      phase: route.phase_at_time(current_time),
      position: route.position_at_time(current_time),
      velocity: route.velocity_at_time(current_time)
    }
  end
end
