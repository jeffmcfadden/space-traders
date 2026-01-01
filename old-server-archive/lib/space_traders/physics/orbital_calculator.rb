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

      # Calculate the absolute x, y position of a celestial object
      # Recursively calculates position considering all parent objects
      # @param object [CelestialObject] The celestial object
      # @return [Hash] { x: Integer, y: Integer } position in km
      def self.absolute_position(object)
        # Base case: star at origin
        if object.parent_id.nil?
          return { x: 0, y: 0 }
        end

        # Get parent position
        parent = object.parent
        parent_pos = absolute_position(parent)

        # Calculate this object's position relative to parent
        x_offset = object.orbital_radius * Math.cos(object.orbital_angle)
        y_offset = object.orbital_radius * Math.sin(object.orbital_angle)

        # Return absolute position (rounded to km)
        {
          x: (parent_pos[:x] + x_offset).round,
          y: (parent_pos[:y] + y_offset).round
        }
      end

      # Calculate distance between two celestial objects
      # @param object1 [CelestialObject] First object
      # @param object2 [CelestialObject] Second object
      # @return [Integer] Distance in km
      def self.distance_between(object1, object2)
        pos1 = absolute_position(object1)
        pos2 = absolute_position(object2)

        dx = pos2[:x] - pos1[:x]
        dy = pos2[:y] - pos1[:y]

        Math.sqrt(dx * dx + dy * dy).round
      end

      # Calculate distance between two positions
      # @param pos1 [Hash] { x: Integer, y: Integer }
      # @param pos2 [Hash] { x: Integer, y: Integer }
      # @return [Integer] Distance in km
      def self.distance_between_positions(pos1, pos2)
        dx = pos2[:x] - pos1[:x]
        dy = pos2[:y] - pos1[:y]

        Math.sqrt(dx * dx + dy * dy).round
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
