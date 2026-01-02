class PlayerShipsController < ApplicationController
  # POST /player_ships/:id/travel
  def travel
    ship = PlayerShip.find(params[:id])

    # Validate ship belongs to current player
    unless ship.player == Current.player
      render json: { error: "Unauthorized - ship does not belong to current player" }, status: :forbidden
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

    # Get acceleration rate from params or use default (0.01 km/s²)
    acceleration = params[:acceleration]&.to_f || 0.01

    # Initiate travel using ship method
    result = ship.travel_to(destination: destination, acceleration: acceleration)

    # Check for errors
    unless result[:success]
      render json: { error: result[:error] }, status: :unprocessable_entity
      return
    end

    # Render success response
    route = result[:route]
    travel_plan = result[:travel_plan]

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
        start_time: result[:start_time],
        arrival_time: result[:arrival_time],
        total_time: result[:total_time],
        iterations: result[:iterations],
        phases: {
          acceleration: {
            duration_seconds: travel_plan.acceleration_time,
            distance_km: travel_plan.acceleration_distance.round
          },
          deceleration: {
            duration_seconds: travel_plan.deceleration_time,
            distance_km: travel_plan.deceleration_distance.round
          }
        },
        max_velocity_km_s: travel_plan.max_velocity.round(2),
        acceleration_km_s2: acceleration
      }
    }
  end
end
