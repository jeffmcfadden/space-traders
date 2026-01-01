class PlayerShipsController < ApplicationController
  # POST /player_ships/:id/travel
  def travel
    ship = PlayerShip.find(params[:id])

    # Validate ship belongs to current player
    unless ship.player == Current.player
      render json: { error: "Unauthorized - ship does not belong to current player" }, status: :forbidden
      return
    end

    # Validate ship is not already traveling
    unless ship.orbiting?
      render json: { error: "Ship is already #{ship.state}" }, status: :unprocessable_entity
      return
    end

    # Find destination by name
    destination_name = params[:destination]
    unless destination_name
      render json: { error: "Missing destination parameter" }, status: :bad_request
      return
    end

    destination = CelestialObject.find_by(name: destination_name)
    unless destination
      render json: { error: "Destination not found: #{destination_name}" }, status: :not_found
      return
    end

    # Can't travel to current location
    if ship.current_location == destination
      render json: { error: "Already at #{destination.name}" }, status: :unprocessable_entity
      return
    end

    # Get current game state
    game_state = GameState.instance
    current_tick = game_state.current_tick
    tick_rate = game_state.tick_rate

    # Calculate route using physics engine
    begin
      result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
        player_ship: ship,
        destination: destination,
        current_tick: current_tick
      )
    rescue => e
      render json: { error: "Route calculation failed: #{e.message}" }, status: :unprocessable_entity
      return
    end

    # Check if calculation converged
    unless result.converged
      render json: {
        error: "Route calculation did not converge after #{result.iterations} iterations. Journey may be too long or complex."
      }, status: :unprocessable_entity
      return
    end

    # Get travel plan and positions
    travel_plan = result.travel_plan
    start_position = result.start_position
    end_position = result.end_position
    total_ticks = result.total_ticks
    arrival_tick = current_tick + total_ticks

    # Check if ship has enough fuel
    fuel_required = travel_plan.fuel_required
    if ship.fuel < fuel_required
      render json: {
        error: "Insufficient fuel",
        required: fuel_required,
        available: ship.fuel
      }, status: :unprocessable_entity
      return
    end

    # Calculate waypoint positions from travel plan
    # We need to calculate displacement vectors for each phase
    # Direction from start to end
    total_distance = Math.sqrt((end_position[:x] - start_position[:x])**2 + (end_position[:y] - start_position[:y])**2)
    direction_x = (end_position[:x] - start_position[:x]) / total_distance
    direction_y = (end_position[:y] - start_position[:y]) / total_distance

    # Acceleration phase end position
    accel_end_position = {
      x: (start_position[:x] + direction_x * travel_plan.acceleration_distance * 1000).round,  # Convert km to m, then back
      y: (start_position[:y] + direction_y * travel_plan.acceleration_distance * 1000).round
    }

    # Coast phase end position
    coast_end_position = {
      x: (start_position[:x] + direction_x * (travel_plan.acceleration_distance + travel_plan.coast_distance) * 1000).round,
      y: (start_position[:y] + direction_y * (travel_plan.acceleration_distance + travel_plan.coast_distance) * 1000).round
    }

    # Create route record
    route = Route.create!(
      player_ship: ship,
      start_x: start_position[:x],
      start_y: start_position[:y],
      accel_end_x: accel_end_position[:x],
      accel_end_y: accel_end_position[:y],
      coast_end_x: coast_end_position[:x],
      coast_end_y: coast_end_position[:y],
      end_x: end_position[:x],
      end_y: end_position[:y],
      start_tick: current_tick,
      accel_end_tick_offset: (travel_plan.acceleration_time / tick_rate).round,
      coast_end_tick_offset: ((travel_plan.acceleration_time + travel_plan.coast_time) / tick_rate).round,
      end_tick_offset: total_ticks,
      acceleration_rate: (ship.total_thrust / ship.total_mass) / 1000.0, # Convert m/s² to km/s² per tick
      max_velocity: travel_plan.max_velocity / 1000.0, # Convert m/s to km/s
      fuel_required: fuel_required
    )

    # Update ship state and deduct fuel
    ship.update!(
      state: "traveling",
      destination: destination,
      arrival_tick: arrival_tick,
      fuel: ship.fuel - fuel_required
    )

    render json: {
      status: "success",
      message: "Travel initiated to #{destination.name}",
      route: {
        id: route.id,
        destination: {
          id: destination.id,
          name: destination.name,
          type: destination.celestial_type
        },
        start_tick: current_tick,
        arrival_tick: arrival_tick,
        total_ticks: total_ticks,
        estimated_duration_seconds: travel_plan.total_time,
        fuel_required: fuel_required,
        fuel_remaining: ship.fuel,
        iterations: result.iterations,
        phases: {
          acceleration: {
            duration_ticks: route.accel_end_tick_offset,
            distance_km: (travel_plan.acceleration_distance * 1000).round  # Convert to km
          },
          coast: {
            duration_ticks: route.coast_end_tick_offset - route.accel_end_tick_offset,
            distance_km: (travel_plan.coast_distance * 1000).round
          },
          deceleration: {
            duration_ticks: route.end_tick_offset - route.coast_end_tick_offset,
            distance_km: (travel_plan.deceleration_distance * 1000).round
          }
        }
      }
    }
  end
end
