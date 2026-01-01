class CelestialNavigator
  # Update all traveling ships for the current game tick
  # Called by Universe.tick to advance ship positions
  def self.update_traveling_ships
    game_state = GameState.instance
    current_tick = game_state.current_tick

    # Find all ships currently traveling
    PlayerShip.where(state: "traveling").find_each do |ship|
      update_ship_position(ship, current_tick)
    end
  end

  # Update a single ship's position along its route
  # @param ship [PlayerShip] The ship to update
  # @param current_tick [Integer] Current game tick
  def self.update_ship_position(ship, current_tick)
    return unless ship.traveling?

    # Check if ship has arrived
    if ship.arrival_tick && current_tick >= ship.arrival_tick
      arrive_at_destination(ship)
      return
    end

    # Ship is still traveling - position is calculated on-demand via route.position_at_tick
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
  # @param current_tick [Integer] Current game tick
  # @return [Hash, nil] Position { x: Integer, y: Integer } or nil if not traveling
  def self.current_position(ship, current_tick)
    return nil unless ship.traveling?

    # Find the active route (most recent)
    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    # Calculate position along route
    route.position_at_tick(current_tick)
  end

  # Get current velocity of a traveling ship
  # @param ship [PlayerShip] The ship
  # @param current_tick [Integer] Current game tick
  # @return [Float, nil] Velocity in km/s or nil if not traveling
  def self.current_velocity(ship, current_tick)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    # Get velocity in km/s from route
    route.velocity_at_tick(current_tick)
  end

  # Get current phase of travel
  # @param ship [PlayerShip] The ship
  # @param current_tick [Integer] Current game tick
  # @return [Symbol, nil] Phase (:acceleration, :coast, :deceleration, :complete) or nil
  def self.current_phase(ship, current_tick)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    route.phase_at_tick(current_tick)
  end

  # Get travel progress information
  # @param ship [PlayerShip] The ship
  # @param current_tick [Integer] Current game tick
  # @return [Hash, nil] Progress info or nil if not traveling
  def self.travel_progress(ship, current_tick)
    return nil unless ship.traveling?

    route = ship.routes.order(created_at: :desc).first
    return nil unless route

    {
      current_tick: current_tick,
      start_tick: route.start_tick,
      end_tick: route.end_tick,
      total_ticks: route.end_tick_offset,
      elapsed_ticks: current_tick - route.start_tick,
      remaining_ticks: route.end_tick - current_tick,
      progress_percent: ((current_tick - route.start_tick).to_f / route.end_tick_offset * 100).round(2),
      phase: route.phase_at_tick(current_tick),
      position: route.position_at_tick(current_tick),
      velocity: route.velocity_at_tick(current_tick)
    }
  end
end
