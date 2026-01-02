require_relative "position"
require_relative "point"

module SpaceTraders
  module Physics
    # Calculations for constant acceleration/deceleration travel
    # Provides utility methods for determining position, velocity, and other
    # properties along a symmetric acceleration/deceleration route
    #
    # NOTE: Acceleration values are in m/s², distances in km, velocities in km/s
    module ConstantAccelerationTravel
      # Convert m/s² to km/s² for internal calculations
      # @param acceleration_m_s2 [Float] Acceleration in m/s²
      # @return [Float] Acceleration in km/s²
      def self.m_s2_to_km_s2(acceleration_m_s2)
        acceleration_m_s2 / 1000.0
      end

      # Calculate position along a route given progress
      # Uses symmetric acceleration/deceleration profile
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @param progress [Float] Progress from 0.0 (start) to 1.0 (end)
      # @return [Position] Position at given progress
      def self.position_along_route(origin:, destination:, acceleration:, progress:)
        raise ArgumentError, "progress must be between 0.0 and 1.0" unless progress.between?(0.0, 1.0)

        return origin if progress == 0.0
        return destination if progress == 1.0

        origin_point = origin.point
        destination_point = destination.point

        # Calculate direction vector
        dx = destination_point.x - origin_point.x
        dy = destination_point.y - origin_point.y
        total_distance = Math.sqrt(dx**2 + dy**2)

        # Normalize direction
        dir_x = dx / total_distance
        dir_y = dy / total_distance

        # Calculate distance traveled based on progress
        # Symmetric profile: accelerate to midpoint, decelerate from midpoint
        if progress <= 0.5
          # Acceleration phase (0.0 to 0.5)
          # Distance grows quadratically: d = 0.5 * a * t²
          # At midpoint (progress=0.5), we've traveled half the distance
          # So we need to scale quadratically within this phase
          phase_progress = progress * 2.0  # 0.0 to 1.0 within acceleration phase
          distance_traveled = (total_distance / 2.0) * (phase_progress ** 2)
        else
          # Deceleration phase (0.5 to 1.0)
          # Mirror of acceleration phase
          phase_progress = (progress - 0.5) * 2.0  # 0.0 to 1.0 within deceleration phase
          # Start at half distance, add remaining distance with inverse quadratic
          distance_traveled = (total_distance / 2.0) * (1.0 + (2.0 * phase_progress - phase_progress ** 2))
        end

        # Calculate new position
        x = origin_point.x + dir_x * distance_traveled
        y = origin_point.y + dir_y * distance_traveled

        Position.from_cartesian(x: x, y: y)
      end

      # Calculate velocity along a route given progress
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @param progress [Float] Progress from 0.0 (start) to 1.0 (end)
      # @return [Float] Velocity in km/s
      def self.velocity_along_route(origin:, destination:, acceleration:, progress:)
        raise ArgumentError, "progress must be between 0.0 and 1.0" unless progress.between?(0.0, 1.0)

        return 0.0 if progress == 0.0 || progress == 1.0

        # Convert m/s² to km/s² for calculations with km distances
        acceleration_km_s2 = m_s2_to_km_s2(acceleration)

        # Calculate total distance and max velocity
        origin_point = origin.point
        destination_point = destination.point
        total_distance = origin_point.distance_to(destination_point)

        # For symmetric profile: max velocity at midpoint
        # v_max = a * t_accel, where t_accel = sqrt(distance / acceleration)
        max_velocity = Math.sqrt(acceleration_km_s2 * total_distance)

        if progress <= 0.5
          # Acceleration phase: velocity increases linearly
          phase_progress = progress * 2.0  # 0.0 to 1.0
          max_velocity * phase_progress
        else
          # Deceleration phase: velocity decreases linearly
          phase_progress = (progress - 0.5) * 2.0  # 0.0 to 1.0
          max_velocity * (1.0 - phase_progress)
        end
      end

      # Calculate maximum velocity reached during travel
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @return [Float] Maximum velocity in km/s
      def self.max_velocity(origin:, destination:, acceleration:)
        # Convert m/s² to km/s² for calculations with km distances
        acceleration_km_s2 = m_s2_to_km_s2(acceleration)

        origin_point = origin.point
        destination_point = destination.point
        total_distance = origin_point.distance_to(destination_point)

        # v_max = sqrt(a * d) for symmetric acceleration/deceleration
        Math.sqrt(acceleration_km_s2 * total_distance)
      end

      # Calculate total travel time for a route
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @return [Float] Total time in seconds
      def self.total_travel_time(origin:, destination:, acceleration:)
        # Convert m/s² to km/s² for calculations with km distances
        acceleration_km_s2 = m_s2_to_km_s2(acceleration)

        origin_point = origin.point
        destination_point = destination.point
        total_distance = origin_point.distance_to(destination_point)

        # For symmetric profile: t = 2 * sqrt(d / a)
        2.0 * Math.sqrt(total_distance / acceleration_km_s2)
      end

      # Determine which phase of travel we're in
      # @param progress [Float] Progress from 0.0 to 1.0
      # @return [Symbol] :acceleration, :deceleration, or :complete
      def self.phase_at_progress(progress)
        raise ArgumentError, "progress must be between 0.0 and 1.0" unless progress.between?(0.0, 1.0)

        return :complete if progress == 1.0

        if progress < 0.5
          :acceleration
        else
          :deceleration
        end
      end

      # Calculate progress given elapsed time
      # @param elapsed_time [Float] Time elapsed in seconds
      # @param total_time [Float] Total travel time in seconds
      # @return [Float] Progress from 0.0 to 1.0
      def self.progress_from_time(elapsed_time:, total_time:)
        raise ArgumentError, "total_time must be positive" if total_time <= 0

        return 0.0 if elapsed_time <= 0
        return 1.0 if elapsed_time >= total_time

        elapsed_time.to_f / total_time
      end

      # Calculate position along route given elapsed time
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @param elapsed_time [Float] Time elapsed in seconds
      # @return [Position] Position at given time
      def self.position_at_time(origin:, destination:, acceleration:, elapsed_time:)
        total_time = total_travel_time(origin: origin, destination: destination, acceleration: acceleration)
        progress = progress_from_time(elapsed_time: elapsed_time, total_time: total_time)
        position_along_route(origin: origin, destination: destination, acceleration: acceleration, progress: progress)
      end

      # Calculate velocity along route given elapsed time
      # @param origin [Position] Starting position
      # @param destination [Position] Ending position
      # @param acceleration [Float] Acceleration rate in m/s²
      # @param elapsed_time [Float] Time elapsed in seconds
      # @return [Float] Velocity in km/s
      def self.velocity_at_time(origin:, destination:, acceleration:, elapsed_time:)
        total_time = total_travel_time(origin: origin, destination: destination, acceleration: acceleration)
        progress = progress_from_time(elapsed_time: elapsed_time, total_time: total_time)
        velocity_along_route(origin: origin, destination: destination, acceleration: acceleration, progress: progress)
      end
    end
  end
end
