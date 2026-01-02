require "test_helper"
require_relative "../../../../lib/space_traders/physics/orbit"
require_relative "../../../../lib/space_traders/physics/position"

module SpaceTraders
  module Physics
    class OrbitTest < ActiveSupport::TestCase
      test "creates orbit with radius and angular velocity" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.001)

        assert_equal 100_000, orbit.radius
        assert_in_delta 0.001, orbit.angular_velocity, 0.0001
      end

      test "creates orbit with radius and period" do
        period = 3600.0  # 1 hour
        orbit = Orbit.from_period(radius: 100_000, period: period)

        assert_equal 100_000, orbit.radius
        # angular_velocity = 2π / period
        expected_velocity = (2 * Math::PI) / period
        assert_in_delta expected_velocity, orbit.angular_velocity, 0.0001
      end

      test "calculates period from angular velocity" do
        angular_velocity = 0.001
        orbit = Orbit.new(radius: 100_000, angular_velocity: angular_velocity)

        expected_period = (2 * Math::PI) / angular_velocity
        assert_in_delta expected_period, orbit.period, 0.01
      end

      test "creates stationary orbit (zero angular velocity)" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0)

        assert_equal 100_000, orbit.radius
        assert_equal 0, orbit.angular_velocity
        assert_equal Float::INFINITY, orbit.period
      end

      test "position_at returns position at given angle" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.001)

        # At angle 0 (pointing right)
        pos = orbit.position_at(angle: 0)
        assert_instance_of Position, pos
        assert_in_delta 100_000, pos.radius, 1
        assert_in_delta 0, pos.theta, 0.001

        # At angle π/2 (pointing up)
        pos = orbit.position_at(angle: Math::PI / 2)
        assert_in_delta 100_000, pos.radius, 1
        assert_in_delta Math::PI / 2, pos.theta, 0.001
      end

      test "position_after_time calculates future position" do
        angular_velocity = 0.001  # radians per second
        orbit = Orbit.new(radius: 100_000, angular_velocity: angular_velocity)

        # Start at angle 0, advance 1000 seconds
        pos = orbit.position_after_time(current_angle: 0, seconds: 1000)

        assert_in_delta 100_000, pos.radius, 1
        # After 1000 seconds at 0.001 rad/s, we've moved 1 radian
        assert_in_delta 1.0, pos.theta, 0.001
      end

      test "position_after_time handles multiple revolutions" do
        angular_velocity = 1.0  # 1 radian per second
        orbit = Orbit.new(radius: 100_000, angular_velocity: angular_velocity)

        # Advance by more than 2π seconds (more than one full orbit)
        time = 10.0  # 10 seconds = ~1.59 orbits
        pos = orbit.position_after_time(current_angle: 0, seconds: time)

        # Should wrap around: 10 rad = 10 - 2π ≈ 3.717 rad
        expected_angle = 10.0 % (2 * Math::PI)
        assert_in_delta expected_angle, pos.theta, 0.001
      end

      test "position_after_time with stationary orbit" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0)

        pos = orbit.position_after_time(current_angle: Math::PI / 4, seconds: 1000)

        # Should stay at same angle
        assert_in_delta Math::PI / 4, pos.theta, 0.001
      end

      test "calculate angular displacement" do
        angular_velocity = 0.01  # radians per second
        orbit = Orbit.new(radius: 100_000, angular_velocity: angular_velocity)

        displacement = orbit.angular_displacement(seconds: 100)

        # 0.01 * 100 = 1.0 radian
        assert_in_delta 1.0, displacement, 0.001
      end

      test "stationary orbit at origin" do
        orbit = Orbit.stationary

        assert_equal 0, orbit.radius
        assert_equal 0, orbit.angular_velocity
        assert orbit.stationary?
      end

      test "detects stationary orbits" do
        stationary = Orbit.new(radius: 100_000, angular_velocity: 0)
        moving = Orbit.new(radius: 100_000, angular_velocity: 0.001)

        assert stationary.stationary?
        refute moving.stationary?
      end

      test "calculates orbital velocity (speed)" do
        # For circular orbit: v = r * ω
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.001)

        expected_velocity = 100_000 * 0.001  # = 100 km/s
        assert_in_delta expected_velocity, orbit.orbital_velocity, 0.1
      end

      test "immutability" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.001)

        assert orbit.frozen?
      end

      test "equality based on radius and angular velocity" do
        orbit1 = Orbit.new(radius: 100_000, angular_velocity: 0.001)
        orbit2 = Orbit.new(radius: 100_000, angular_velocity: 0.001)
        orbit3 = Orbit.new(radius: 200_000, angular_velocity: 0.001)

        assert_equal orbit1, orbit2
        refute_equal orbit1, orbit3
      end

      test "to_h returns orbital parameters" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.001)
        hash = orbit.to_h

        assert_equal 100_000, hash[:radius]
        assert_in_delta 0.001, hash[:angular_velocity], 0.0001
        assert hash[:period]
      end

      test "handles Earth-like orbit" do
        # Earth orbits at ~150 million km with period of ~365.25 days
        radius = 149_600_000  # km
        period = 365.25 * 24 * 60 * 60  # seconds
        orbit = Orbit.from_period(radius: radius, period: period)

        assert_equal radius, orbit.radius
        assert_in_delta period, orbit.period, 1.0

        # Check that it can calculate position
        pos = orbit.position_after_time(current_angle: 0, seconds: period / 4)
        # After 1/4 period, should be at π/2 radians
        assert_in_delta Math::PI / 2, pos.theta, 0.01
      end

      test "handles Moon-like orbit" do
        # Moon orbits Earth at ~384,400 km with period of ~27.3 days
        radius = 384_400  # km
        period = 27.3 * 24 * 60 * 60  # seconds
        orbit = Orbit.from_period(radius: radius, period: period)

        assert_equal radius, orbit.radius
        assert_in_delta period, orbit.period, 1.0
      end

      test "position_after_time with negative time" do
        orbit = Orbit.new(radius: 100_000, angular_velocity: 0.01)

        # Going backward in time
        pos = orbit.position_after_time(current_angle: Math::PI, seconds: -100)

        # Should move backward: π - (0.01 * 100) = π - 1
        expected_angle = (Math::PI - 1.0) % (2 * Math::PI)
        assert_in_delta expected_angle, pos.theta, 0.001
      end
    end
  end
end
