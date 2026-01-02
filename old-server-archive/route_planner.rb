class ConvergenceFailure < StandardError; end

class RoutePlanner

  MAX_ERROR_TOLERANCE_KM = 250.0 # km

  # @param player_ship [PlayerShip] The ship to plan the route for
  # @param origin [CelestialObject] The starting location
  # @param destination [CelestialObject] The target location
  # @param acceleration [Float] Acceleration/Deceleration in m/s² (default: 10)
  # @param max_velocity [Float] Maximum velocity to reach in m/s. Will coast after that if specified. (optional)
  # @return [Route, nil] The planned route, or nil if planning failed
  def self.route_for(player_ship:, destination:, acceleration: 10, max_velocity: nil)
    rp = RoutePlanner.new
    rp.integrate_destination_position(
      origin: player_ship,
      destination: destination,
      acceleration: acceleration,
      max_velocity: max_velocity
    )

    nil
  end

  # Integrate the position of the destination considering orbital mechanics
  # @param origin [CelestialObject] The starting location
  # @param destination [CelestialObject] The target location
  # @param acceleration [Float] Acceleration/Deceleration in m/s²
  # @param max_velocity [Float] Maximum velocity to reach in m/s. Will coast after that if specified. (optional)
  # @return [Float] Total distance covered in km
  def integrate_destination_position(origin:, destination:, acceleration: 10, max_velocity: nil)

    start_point = origin.position

    iteration_count = 0
    max_iterations = 12
    @acceleration = acceleration

    @estimated_end_position = destination.position

    loop do
      if iteration_count > max_iterations
        raise ConvergenceFailure, "Route planning did not converge after #{max_iterations} iterations"
      end

      @d = start_point.distance_to(@estimated_end_position)
      @half_d = @d / 2.0

      # Determine if we will exceed max velocity
      if max_velocity
        time_to_max_velocity = max_velocity / acceleration
        distance_to_max_velocity = 0.5 * acceleration * time_to_max_velocity**2
        if distance_to_max_velocity * 2 < @d
          # We will reach max velocity and coast
          @time_accel = time_to_max_velocity
          @time_decel = time_to_max_velocity
          @distance_accel = distance_to_max_velocity
          @distance_decel = distance_to_max_velocity
          @distance_coast = @d - (@distance_accel + @distance_decel)
          @time_coast = @distance_coast / max_velocity
        else
          # We will not reach max velocity
          calculate_intermediates_no_coast
        end
      else
        # No max velocity, just accelerate and decelerate
        calculate_intermediates_no_coast
      end

      @destination_position_at_arrival_time = destination.position_in(@time_accel + @time_coast + @time_decel + @time_coast)

      @position_estimate_error = @destination_position_at_arrival_time - start_point

      # We converged
      if @position_estimate_error < MAX_ERROR_TOLERANCE_KM
        return @d
      else
        # Update our estimated end position and iterate
        @estimated_end_position = @destination_position_at_arrival_time
      end

      iteration_count += 1
    end
  end

  private

  def calculate_intermediates_no_coast
    @time_accel = Math.sqrt(@half_d / @acceleration)
    @time_decel = @time_accel
    @distance_accel = @half_d
    @distance_decel = @half_d
    @distance_coast = 0
    @time_coast = 0
  end

end