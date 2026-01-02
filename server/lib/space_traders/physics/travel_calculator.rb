require_relative "constants"
require_relative "fuel_calculator"

module SpaceTraders
  module Physics
    # Calculator for ship travel with constant acceleration profiles
    # Handles: accelerate → coast → decelerate
    class TravelCalculator
      include Constants

      # Result object for travel calculations
      TravelPlan = Struct.new(
        :total_time,           # Total travel time in seconds
        :acceleration_time,    # Time spent accelerating (seconds)
        :deceleration_time,    # Time spent decelerating (seconds)
        :max_velocity,         # Maximum velocity reached (km/s)
        :acceleration_distance,# Distance during acceleration (km)
        :deceleration_distance # Distance during deceleration (km)
      )

      # Simplified travel calculation: constant acceleration/deceleration only
      # No coast phase, no fuel/mass/thrust calculations
      # @param distance [Float] Travel distance in km
      # @param acceleration [Float] Acceleration rate in m/s² (default: 10 m/s²)
      # @return [TravelPlan] Complete travel plan
      def self.calculate_travel(distance:, acceleration: 10)
        raise ArgumentError, "Distance must be positive" if distance <= 0
        raise ArgumentError, "Acceleration must be positive" if acceleration <= 0

        # Convert m/s² to km/s² for calculations with km distances
        acceleration_km_s2 = acceleration / 1000.0

        # Symmetric acceleration/deceleration profile
        # Distance = 2 * (0.5 * a * t²) = a * t²
        # So: t = sqrt(distance / acceleration)
        accel_time = Math.sqrt(distance / acceleration_km_s2)
        decel_time = accel_time  # Symmetric

        # Maximum velocity at midpoint
        max_velocity = acceleration_km_s2 * accel_time

        # Distance for each phase (half each)
        accel_distance = distance / 2.0
        decel_distance = distance / 2.0

        # Total time
        total_time = accel_time + decel_time

        TravelPlan.new(
          total_time,
          accel_time,
          decel_time,
          max_velocity,
          accel_distance,
          decel_distance
        )
      end

      # Calculate the time when a ship will arrive
      # @param current_time [Numeric] Current game time in seconds
      # @param travel_time [Float] Travel time in seconds
      # @return [Float] Arrival time in seconds
      def self.arrival_time(current_time, travel_time)
        current_time + travel_time
      end
    end
  end
end
