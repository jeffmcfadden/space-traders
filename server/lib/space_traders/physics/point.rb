module SpaceTraders
  module Physics
    # Plain Old Ruby Object for 2D point operations
    # Immutable value object for representing positions in 2D space
    class Point
      attr_reader :x, :y

      def initialize(x, y)
        @x = x.to_i
        @y = y.to_i
        freeze
      end

      # Factory Methods
      # ================

      # Create a Point from a hash with :x and :y keys
      # @param hash [Hash] { x: Integer, y: Integer }
      # @return [Point]
      def self.from_hash(hash)
        new(hash[:x], hash[:y])
      end

      class << self
        alias_method :from_h, :from_hash
      end

      # Create a Point from an array [x, y]
      # @param array [Array<Numeric>]
      # @return [Point]
      def self.from_array(array)
        new(array[0], array[1])
      end

      class << self
        alias_method :from_a, :from_array
      end

      # Create a Point at the origin (0, 0)
      # @return [Point]
      def self.zero
        new(0, 0)
      end

      # Create a Point from polar coordinates
      # @param r [Numeric] radius/distance from origin
      # @param theta [Numeric] angle in radians
      # @return [Point]
      def self.from_polar(r, theta)
        new(r * Math.cos(theta), r * Math.sin(theta))
      end

      # Arithmetic Operations
      # =====================

      # Add two points (vector addition)
      # @param other [Point]
      # @return [Point]
      def +(other)
        Point.new(x + other.x, y + other.y)
      end

      # Subtract two points (vector subtraction)
      # @param other [Point]
      # @return [Point]
      def -(other)
        Point.new(x - other.x, y - other.y)
      end

      # Multiply by a scalar
      # @param scalar [Numeric]
      # @return [Point]
      def *(scalar)
        Point.new(x * scalar, y * scalar)
      end

      # Divide by a scalar
      # @param scalar [Numeric]
      # @return [Point]
      def /(scalar)
        raise ArgumentError, "Cannot divide by zero" if scalar == 0
        Point.new(x / scalar.to_f, y / scalar.to_f)
      end

      # Negate the point (flip direction)
      # @return [Point]
      def -@
        Point.new(-x, -y)
      end

      # Geometric Operations
      # ====================

      # Calculate Euclidean distance to another point
      # @param other [Point]
      # @return [Float]
      def distance_to(other)
        Math.sqrt(distance_squared_to(other))
      end

      # Calculate squared distance (faster than distance_to when comparing distances)
      # @param other [Point]
      # @return [Integer]
      def distance_squared_to(other)
        dx = other.x - x
        dy = other.y - y
        dx * dx + dy * dy
      end

      # Calculate Manhattan distance to another point
      # @param other [Point]
      # @return [Integer]
      def manhattan_distance_to(other)
        (other.x - x).abs + (other.y - y).abs
      end

      # Calculate the magnitude (length) of this point as a vector from origin
      # @return [Float]
      def magnitude
        Math.sqrt(x * x + y * y)
      end
      alias_method :length, :magnitude

      # Calculate squared magnitude (faster when comparing magnitudes)
      # @return [Integer]
      def magnitude_squared
        x * x + y * y
      end

      # Return a normalized version of this point (unit vector)
      # @return [Point]
      def normalize
        mag = magnitude
        return Point.zero if mag == 0
        Point.new(x / mag, y / mag)
      end

      # Calculate dot product with another point
      # @param other [Point]
      # @return [Numeric]
      def dot(other)
        x * other.x + y * other.y
      end

      # Calculate cross product with another point (returns scalar in 2D)
      # @param other [Point]
      # @return [Numeric]
      def cross(other)
        x * other.y - y * other.x
      end

      # Calculate angle to another point in radians
      # @param other [Point]
      # @return [Float] angle in radians
      def angle_to(other)
        Math.atan2(other.y - y, other.x - x)
      end

      # Calculate the angle of this point from origin in radians
      # @return [Float] angle in radians
      def angle
        Math.atan2(y, x)
      end

      # Rotate this point around the origin by an angle
      # @param theta [Numeric] angle in radians
      # @return [Point]
      def rotate(theta)
        cos_theta = Math.cos(theta)
        sin_theta = Math.sin(theta)
        new_x = x * cos_theta - y * sin_theta
        new_y = x * sin_theta + y * cos_theta
        Point.new(new_x, new_y)
      end

      # Rotate this point around another point
      # @param center [Point] point to rotate around
      # @param theta [Numeric] angle in radians
      # @return [Point]
      def rotate_around(center, theta)
        translated = self - center
        rotated = translated.rotate(theta)
        rotated + center
      end

      # Linear interpolation between this point and another
      # @param other [Point] target point
      # @param t [Float] interpolation factor (0.0 = this point, 1.0 = other point)
      # @return [Point]
      def lerp(other, t)
        Point.new(
          x + (other.x - x) * t,
          y + (other.y - y) * t
        )
      end

      # Predicates
      # ==========

      # Check if this is the zero point (origin)
      # @return [Boolean]
      def zero?
        x == 0 && y == 0
      end

      # Check if two points are within a certain distance of each other
      # @param other [Point]
      # @param distance [Numeric]
      # @return [Boolean]
      def near?(other, distance)
        distance_squared_to(other) <= distance * distance
      end

      # Comparison & Conversion
      # =======================

      # Check equality
      # @param other [Point]
      # @return [Boolean]
      def ==(other)
        return false unless other.is_a?(Point)
        x == other.x && y == other.y
      end

      # Check equality for hash key usage
      # @param other [Point]
      # @return [Boolean]
      def eql?(other)
        self == other
      end

      # Generate hash code for hash key usage
      # @return [Integer]
      def hash
        [x, y].hash
      end

      # Convert to hash
      # @return [Hash]
      def to_h
        { x: x, y: y }
      end

      # Convert to array
      # @return [Array<Integer>]
      def to_a
        [x, y]
      end

      # String representation
      # @return [String]
      def to_s
        "(#{x}, #{y})"
      end

      # Detailed string representation
      # @return [String]
      def inspect
        "#<Point x=#{x} y=#{y}>"
      end
    end
  end
end
