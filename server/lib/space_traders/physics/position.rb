module SpaceTraders
  module Physics
    # Position represents a location in 2D space using polar coordinates internally.
    # This allows for efficient orbital mechanics calculations while providing
    # convenient Cartesian coordinate access through the Point class.
    #
    # Internally stores radius (distance from origin) and theta (angle in radians).
    # All angle normalization is handled automatically to keep theta in [0, 2π).
    class Position
      attr_reader :radius, :theta

      # Create a new Position from polar coordinates
      # @param radius [Numeric] Distance from origin (must be non-negative)
      # @param theta [Numeric] Angle in radians (will be normalized to [0, 2π))
      def initialize(radius:, theta:, r: nil, angle: nil, θ: nil)
        radius ||= r
        theta  ||= angle || θ

        raise ArgumentError, "radius must be provided" if radius.nil?
        raise ArgumentError, "theta must be provided" if theta.nil?

        @radius = radius.abs
        @theta  = normalize_angle(theta)
        freeze
      end

      # @return [Numeric] Alias for radius
      def r
        radius
      end

      # @return [Numeric] Alias for theta
      def angle
        theta
      end

      # @return [Numeric] Alias for theta
      def θ
        theta
      end

      # Factory Methods
      # ================

      # Create a Position from Cartesian coordinates
      # @param x [Numeric] X coordinate
      # @param y [Numeric] Y coordinate
      # @return [Position]
      def self.from_cartesian(x:, y:)
        radius = Math.sqrt(x * x + y * y)
        theta = Math.atan2(y, x)
        new(radius: radius, theta: theta)
      end

      # Create a Position from a Point object
      # @param point [Point] Point object with x and y coordinates
      # @return [Position]
      def self.from_point(point)
        from_cartesian(x: point.x, y: point.y)
      end

      # Create a Position at the origin (0, 0)
      # @return [Position]
      def self.zero
        new(radius: 0, theta: 0)
      end

      # Conversion Methods
      # ==================

      # Convert this Position to a Point object in Cartesian coordinates
      # @return [Point]
      def point
        Point.from_polar(radius, theta)
      end

      # Delegation Methods (delegate to Point for geometric operations)
      # ================================================================

      # Calculate distance to another Position
      # @param other [Position]
      # @return [Float] Distance in same units as radius
      def distance_to(other)
        point.distance_to(other.point)
      end

      # Calculate angle to another Position
      # @param other [Position]
      # @return [Float] Angle in radians
      def angle_to(other)
        point.angle_to(other.point)
      end

      # Calculate magnitude (distance from origin)
      # @return [Float]
      def magnitude
        radius
      end

      # Comparison & Conversion
      # =======================

      # Check equality based on polar coordinates
      # @param other [Position]
      # @return [Boolean]
      def ==(other)
        return false unless other.is_a?(Position)
        # Compare with small tolerance for floating point errors
        (radius - other.radius).abs < 0.001 &&
          (theta - other.theta).abs < 0.001
      end

      # Check equality for hash key usage
      # @param other [Position]
      # @return [Boolean]
      def eql?(other)
        self == other
      end

      # Generate hash code for hash key usage
      # @return [Integer]
      def hash
        [radius.round(3), theta.round(3)].hash
      end

      # Convert to hash with polar coordinates
      # @return [Hash]
      def to_h
        { radius: radius, theta: theta }
      end

      # String representation
      # @return [String]
      def to_s
        "(radius: #{radius.round(2)}, theta: #{theta.round(4)})"
      end

      # Detailed string representation
      # @return [String]
      def inspect
        "#<Position radius=#{radius} theta=#{theta}>"
      end

      private

      # Normalize an angle to the range [0, 2π)
      # @param angle [Numeric] Angle in radians
      # @return [Float] Normalized angle
      def normalize_angle(angle)
        two_pi = 2 * Math::PI
        normalized = angle % two_pi
        # Handle negative angles
        normalized += two_pi if normalized < 0
        normalized
      end
    end
  end
end
