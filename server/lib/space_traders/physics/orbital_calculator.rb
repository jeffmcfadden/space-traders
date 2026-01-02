require_relative "constants"

module SpaceTraders
  module Physics
    # Calculator for orbital mechanics
    # Handles updating positions of celestial objects in circular orbits
    class OrbitalCalculator
      include Constants

      # Update the orbital angle of a celestial object
      # @param current_angle [Float] Current orbital angle in radians
      # @param angular_velocity [Float] Angular velocity in radians per second
      # @param delta_time [Float] Time elapsed in seconds
      # @return [Float] New orbital angle normalized to [0, 2π]
      def self.update_angle(current_angle, angular_velocity, delta_time = DEFAULT_TICK_DURATION)
        new_angle = current_angle + (angular_velocity * delta_time)
        normalize_angle(new_angle)
      end

      # Normalize an angle to the range [0, 2π]
      # @param angle [Float] Angle in radians
      # @return [Float] Normalized angle
      def self.normalize_angle(angle)
        # Use modulo to wrap angle to [0, 2π]
        normalized = angle % TWO_PI
        normalized < 0 ? normalized + TWO_PI : normalized
      end

      # Calculate the absolute position of a celestial object
      # Delegates to the object's absolute_position method
      # @param object [CelestialObject] The celestial object
      # @return [Position] Absolute position
      def self.absolute_position(object)
        object.absolute_position
      end

      # Calculate distance between two celestial objects
      # @param object1 [CelestialObject] First object
      # @param object2 [CelestialObject] Second object
      # @return [Float] Distance in km
      def self.distance_between(object1, object2)
        pos1 = absolute_position(object1)
        pos2 = absolute_position(object2)
        pos1.distance_to(pos2)
      end

      # Calculate distance between two positions
      # @param pos1 [Position] First position
      # @param pos2 [Position] Second position
      # @return [Float] Distance in km
      def self.distance_between_positions(pos1, pos2)
        pos1.distance_to(pos2)
      end

      # Calculate angular velocity from orbital period
      # @param period [Float] Orbital period in seconds
      # @return [Float] Angular velocity in radians per second
      def self.angular_velocity_from_period(period)
        TWO_PI / period
      end

      # Calculate orbital period from angular velocity
      # @param angular_velocity [Float] Angular velocity in radians per second
      # @return [Float] Orbital period in seconds
      def self.period_from_angular_velocity(angular_velocity)
        TWO_PI / angular_velocity
      end
    end
  end
end
