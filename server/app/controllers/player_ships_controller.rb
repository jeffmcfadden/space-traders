require_relative '../../lib/space_traders/physics/unit_conversion'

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
    current_time = game_state.current_time

    # Calculate route using physics engine
    # Using the new Orbit-based interface for cleaner separation of concerns
    begin
      result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
        player_ship: ship,
        destination_position: destination.absolute_position,
        destination_orbit: destination.orbit,
        destination_angle: destination.orbital_angle,
        current_time: current_time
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
    start_position_obj = result.start_position
    end_position_obj = result.end_position
    total_time = result.total_time
    arrival_time = current_time + total_time

    # Convert Position objects to Cartesian coordinates
    start_point = start_position_obj.point
    end_point = end_position_obj.point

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
    total_distance = start_point.distance_to(end_point)
    direction_x = (end_point.x - start_point.x) / total_distance
    direction_y = (end_point.y - start_point.y) / total_distance

    # Acceleration phase end position
    accel_end_position = {
      x: (start_point.x + direction_x * travel_plan.acceleration_distance).round,
      y: (start_point.y + direction_y * travel_plan.acceleration_distance).round
    }

    # Coast phase end position
    coast_end_position = {
      x: (start_point.x + direction_x * (travel_plan.acceleration_distance + travel_plan.coast_distance)).round,
      y: (start_point.y + direction_y * (travel_plan.acceleration_distance + travel_plan.coast_distance)).round
    }

    # Create route record (stores time values in seconds, even though columns are named "tick")
    route = Route.create!(
      player_ship: ship,
      start_x: start_point.x,
      start_y: start_point.y,
      accel_end_x: accel_end_position[:x],
      accel_end_y: accel_end_position[:y],
      coast_end_x: coast_end_position[:x],
      coast_end_y: coast_end_position[:y],
      end_x: end_point.x,
      end_y: end_point.y,
      start_time: current_time,
      accel_end_time_offset: travel_plan.acceleration_time,
      coast_end_time_offset: travel_plan.acceleration_time + travel_plan.coast_time,
      end_time_offset: total_time,
      acceleration_rate: (ship.total_thrust / ship.total_mass).m_to_km, # Convert m/s² to km/s²
      max_velocity: travel_plan.max_velocity.m_to_km, # Convert m/s to km/s
      fuel_required: fuel_required
    )

    # Update ship state and deduct fuel
    ship.update!(
      state: "traveling",
      destination: destination,
      arrival_time: arrival_time,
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
        start_time: current_time,
        arrival_time: arrival_time,
        total_time: total_time,
        estimated_duration_seconds: travel_plan.total_time,
        fuel_required: fuel_required,
        fuel_remaining: ship.fuel,
        iterations: result.iterations,
        phases: {
          acceleration: {
            duration_seconds: route.accel_end_time_offset,
            distance_km: travel_plan.acceleration_distance.round  # Already in km
          },
          coast: {
            duration_seconds: route.coast_end_time_offset - route.accel_end_time_offset,
            distance_km: travel_plan.coast_distance.round  # Already in km
          },
          deceleration: {
            duration_seconds: route.end_time_offset - route.coast_end_time_offset,
            distance_km: travel_plan.deceleration_distance.round  # Already in km
          }
        }
      }
    }
  end
end
