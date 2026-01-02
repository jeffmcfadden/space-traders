require "test_helper"


module SpaceTraders
  module Physics
    class PositionTest < ActiveSupport::TestCase
      test "creates position from polar coordinates" do
        pos = Position.new(radius: 100, theta: Math::PI / 4)

        assert_equal 100, pos.radius
        assert_in_delta Math::PI / 4, pos.theta, 0.0001
      end

      test "creates position from cartesian coordinates" do
        pos = Position.from_cartesian(x: 100, y: 0)

        assert_equal 100, pos.radius
        assert_in_delta 0, pos.theta, 0.0001
      end

      test "creates position from Point object" do
        point = Point.new(0, 100)
        pos = Position.from_point(point)

        assert_equal 100, pos.radius
        assert_in_delta Math::PI / 2, pos.theta, 0.0001
      end

      test "creates position at origin" do
        pos = Position.zero

        assert_equal 0, pos.radius
        assert_equal 0, pos.theta
      end

      test "converts to Point object" do
        pos = Position.new(radius: 100, theta: 0)
        point = pos.point

        assert_instance_of Point, point
        assert_equal 100, point.x
        assert_equal 0, point.y
      end

      test "converts to Point with various angles" do
        # 0 degrees - positive x axis
        pos = Position.new(radius: 100, theta: 0)
        point = pos.point
        assert_in_delta 100, point.x, 1
        assert_in_delta 0, point.y, 1

        # 90 degrees - positive y axis
        pos = Position.new(radius: 100, theta: Math::PI / 2)
        point = pos.point
        assert_in_delta 0, point.x, 1
        assert_in_delta 100, point.y, 1

        # 180 degrees - negative x axis
        pos = Position.new(radius: 100, theta: Math::PI)
        point = pos.point
        assert_in_delta(-100, point.x, 1)
        assert_in_delta 0, point.y, 1

        # 270 degrees - negative y axis
        pos = Position.new(radius: 100, theta: 3 * Math::PI / 2)
        point = pos.point
        assert_in_delta 0, point.x, 1
        assert_in_delta(-100, point.y, 1)
      end

      test "cartesian to polar and back preserves position" do
        original_x = 300
        original_y = 400

        pos = Position.from_cartesian(x: original_x, y: original_y)
        point = pos.point

        assert_in_delta original_x, point.x, 1
        assert_in_delta original_y, point.y, 1
      end

      test "polar to cartesian to polar preserves position" do
        original_radius = 500
        original_theta = Math::PI / 3

        pos = Position.new(radius: original_radius, theta: original_theta)
        pos2 = Position.from_point(pos.point)

        assert_in_delta original_radius, pos2.radius, 1
        assert_in_delta original_theta, pos2.theta, 0.001
      end

      test "distance_to delegates to Point" do
        pos1 = Position.from_cartesian(x: 0, y: 0)
        pos2 = Position.from_cartesian(x: 300, y: 400)

        distance = pos1.distance_to(pos2)

        assert_in_delta 500, distance, 1
      end

      test "distance_to with polar positions" do
        pos1 = Position.new(radius: 100, theta: 0)
        pos2 = Position.new(radius: 100, theta: Math::PI)

        distance = pos1.distance_to(pos2)

        # Two points on opposite sides of a circle, radius 100
        assert_in_delta 200, distance, 1
      end

      test "angle_to delegates to Point" do
        pos1 = Position.from_cartesian(x: 0, y: 0)
        pos2 = Position.from_cartesian(x: 100, y: 100)

        angle = pos1.angle_to(pos2)

        # 45 degrees in radians
        assert_in_delta Math::PI / 4, angle, 0.001
      end

      test "angle_to returns correct angles for cardinal directions" do
        origin = Position.zero

        # East (0 degrees)
        east = Position.from_cartesian(x: 100, y: 0)
        assert_in_delta 0, origin.angle_to(east), 0.001

        # North (90 degrees)
        north = Position.from_cartesian(x: 0, y: 100)
        assert_in_delta Math::PI / 2, origin.angle_to(north), 0.001

        # West (180 degrees)
        west = Position.from_cartesian(x: -100, y: 0)
        assert_in_delta Math::PI, origin.angle_to(west).abs, 0.001

        # South (270 degrees or -90 degrees)
        south = Position.from_cartesian(x: 0, y: -100)
        assert_in_delta(-Math::PI / 2, origin.angle_to(south), 0.001)
      end

      test "normalizes theta to 0..2π range" do
        # Angle greater than 2π
        pos = Position.new(radius: 100, theta: 3 * Math::PI)
        assert_in_delta Math::PI, pos.theta, 0.001

        # Negative angle
        pos = Position.new(radius: 100, theta: -Math::PI / 2)
        assert_in_delta 3 * Math::PI / 2, pos.theta, 0.001

        # Multiple rotations
        pos = Position.new(radius: 100, theta: 5 * Math::PI)
        assert_in_delta Math::PI, pos.theta, 0.001
      end

      test "handles zero position" do
        pos = Position.zero

        assert_equal 0, pos.radius
        point = pos.point
        assert_equal 0, point.x
        assert_equal 0, point.y
      end

      test "zero position distance to another position" do
        zero = Position.zero
        other = Position.from_cartesian(x: 300, y: 400)

        assert_in_delta 500, zero.distance_to(other), 1
        assert_in_delta 500, other.distance_to(zero), 1
      end

      test "position equality based on polar coordinates" do
        pos1 = Position.new(radius: 100, theta: Math::PI / 4)
        pos2 = Position.new(radius: 100, theta: Math::PI / 4)
        pos3 = Position.new(radius: 100, theta: Math::PI / 2)

        assert_equal pos1, pos2
        refute_equal pos1, pos3
      end

      test "positions with equivalent cartesian coordinates are equal" do
        pos1 = Position.from_cartesian(x: 100, y: 100)
        pos2 = Position.from_cartesian(x: 100, y: 100)

        # Should be equal within floating point tolerance
        assert_in_delta pos1.radius, pos2.radius, 0.001
        assert_in_delta pos1.theta, pos2.theta, 0.001
      end

      test "position is immutable" do
        pos = Position.new(radius: 100, theta: Math::PI / 4)

        assert pos.frozen?
      end

      test "can use positions as hash keys" do
        pos1 = Position.new(radius: 100, theta: Math::PI / 4)
        pos2 = Position.new(radius: 100, theta: Math::PI / 4)

        hash = { pos1 => "value" }

        assert_equal "value", hash[pos2]
      end

      test "to_h returns polar coordinates" do
        pos = Position.new(radius: 100, theta: Math::PI / 4)
        hash = pos.to_h

        assert_equal 100, hash[:radius]
        assert_in_delta Math::PI / 4, hash[:theta], 0.0001
      end

      test "to_s returns readable format" do
        pos = Position.new(radius: 100, theta: Math::PI / 4)
        str = pos.to_s

        assert_includes str, "100"
        assert_includes str, "radius"
      end

      test "delegates magnitude to point" do
        pos = Position.from_cartesian(x: 300, y: 400)

        # Magnitude should equal radius for positions from origin
        assert_in_delta pos.radius, pos.magnitude, 1
      end

      test "works with negative cartesian coordinates" do
        pos = Position.from_cartesian(x: -100, y: -100)

        # Should be in third quadrant
        assert pos.radius > 0
        assert pos.theta > Math::PI
        assert pos.theta < 3 * Math::PI / 2

        # Convert back to verify
        point = pos.point
        assert_in_delta(-100, point.x, 1)
        assert_in_delta(-100, point.y, 1)
      end

      test "handles very small radii" do
        pos = Position.new(radius: 0.001, theta: Math::PI / 4)
        point = pos.point

        # Should work without errors, just very close to origin
        assert point.x.abs < 1
        assert point.y.abs < 1
      end

      test "handles large radii" do
        pos = Position.new(radius: 1_000_000, theta: 0)
        point = pos.point

        assert_in_delta 1_000_000, point.x, 10
        assert_in_delta 0, point.y, 10
      end
    end
  end
end
