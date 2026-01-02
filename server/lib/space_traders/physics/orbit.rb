require_relative 'position'

module SpaceTraders
  module Physics
    # Orbit represents a simple circular orbit
    #
    # For circular orbits, we only need:
    # - radius: distance from the center
    # - angular_velocity: how fast the object moves around the orbit (radians/second)
    #
    # From these we can calculate:
    # - period: time for one complete orbit
    # - orbital_velocity: linear speed along the orbit
    # - position at any given time
    class Orbit
      attr_reader :radius, :angular_velocity

      # Create a new circular orbit
      # @param radius [Numeric] Orbital radius in km
      # @param angular_velocity [Numeric] Angular velocity in radians per second
      def initialize(radius:, angular_velocity:)
        @radius = radius.to_f
        @angular_velocity = angular_velocity.to_f
        freeze
      end

      # Factory Methods
      # ================

      # Create an orbit from radius and period
      # @param radius [Numeric] Orbital radius in km
      # @param period [Numeric] Orbital period in seconds
      # @return [Orbit]
      def self.from_period(radius:, period:)
        angular_velocity = (2 * Math::PI) / period
        new(radius: radius, angular_velocity: angular_velocity)
      end

      # Create a stationary orbit at the origin
      # @return [Orbit]
      def self.stationary
        new(radius: 0, angular_velocity: 0)
      end

      # Orbital Properties
      # ==================

      # Calculate the orbital period (time for one complete orbit)
      # @return [Float] Period in seconds (Infinity for stationary orbits)
      def period
        return Float::INFINITY if angular_velocity == 0
        (2 * Math::PI) / angular_velocity
      end

      # Calculate the linear orbital velocity (speed along the orbit)
      # For circular orbit: v = r * ω
      # @return [Float] Velocity in km/s
      def orbital_velocity
        radius * angular_velocity
      end

      # Check if this is a stationary orbit (no motion)
      # @return [Boolean]
      def stationary?
        angular_velocity == 0
      end

      # Position Calculations
      # =====================

      # Get position at a specific angle in the orbit
      # @param angle [Numeric] Angle in radians
      # @return [Position] Position at that angle
      def position_at(angle:)
        Position.new(radius: radius, theta: angle)
      end

      # Calculate position after elapsed time from a starting angle
      # @param current_angle [Numeric] Starting angle in radians
      # @param seconds [Numeric] Time elapsed in seconds (can be negative)
      # @return [Position] Position after the elapsed time
      def position_after_time(current_angle:, seconds:)
        displacement = angular_displacement(seconds: seconds)
        new_angle = current_angle + displacement
        Position.new(radius: radius, theta: new_angle)
      end

      # Calculate angular displacement over time
      # @param seconds [Numeric] Time in seconds
      # @return [Float] Angular displacement in radians
      def angular_displacement(seconds:)
        angular_velocity * seconds
      end

      # Comparison & Conversion
      # =======================

      # Check equality based on orbital parameters
      # @param other [Orbit]
      # @return [Boolean]
      def ==(other)
        return false unless other.is_a?(Orbit)
        (radius - other.radius).abs < 0.001 &&
          (angular_velocity - other.angular_velocity).abs < 0.000001
      end

      # Check equality for hash key usage
      # @param other [Orbit]
      # @return [Boolean]
      def eql?(other)
        self == other
      end

      # Generate hash code for hash key usage
      # @return [Integer]
      def hash
        [radius.round(3), angular_velocity.round(6)].hash
      end

      # Convert to hash
      # @return [Hash]
      def to_h
        {
          radius: radius,
          angular_velocity: angular_velocity,
          period: period.finite? ? period : nil,
          orbital_velocity: orbital_velocity
        }
      end

      # String representation
      # @return [String]
      def to_s
        if stationary?
          "(stationary orbit)"
        else
          "(r: #{radius.round(0)} km, period: #{(period / 86400).round(2)} days)"
        end
      end

      # Detailed string representation
      # @return [String]
      def inspect
        "#<Orbit radius=#{radius} angular_velocity=#{angular_velocity}>"
      end
    end
  end
end
