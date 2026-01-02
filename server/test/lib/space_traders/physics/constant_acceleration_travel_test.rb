require "test_helper"
require_relative "../../../../lib/space_traders/physics/constant_acceleration_travel"
require_relative "../../../../lib/space_traders/physics/position"

module SpaceTraders
  module Physics
    class ConstantAccelerationTravelTest < ActiveSupport::TestCase
      def setup
        @origin = Position.from_cartesian(x: 0, y: 0)
        @destination = Position.from_cartesian(x: 1000, y: 0)  # 1000 km away
        @acceleration = 10  # m/s²
      end

      test "position_along_route at start returns origin" do
        position = ConstantAccelerationTravel.position_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.0
        )

        assert_in_delta 0, position.point.x, 0.1
        assert_in_delta 0, position.point.y, 0.1
      end

      test "position_along_route at end returns destination" do
        position = ConstantAccelerationTravel.position_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 1.0
        )

        assert_in_delta 1000, position.point.x, 0.1
        assert_in_delta 0, position.point.y, 0.1
      end

      test "position_along_route at midpoint is halfway" do
        position = ConstantAccelerationTravel.position_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.5
        )

        assert_in_delta 500, position.point.x, 1.0
        assert_in_delta 0, position.point.y, 0.1
      end

      test "position_along_route at 25% progress" do
        # At 25% progress, we're halfway through acceleration phase
        # Distance should be less than 250 km due to quadratic growth
        position = ConstantAccelerationTravel.position_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.25
        )

        # Should be at 25% of half distance = 12.5% of total
        # But with quadratic: (0.5)^2 * 50% = 0.25 * 500 = 125 km
        assert_in_delta 125, position.point.x, 1.0
      end

      test "position_along_route raises error for invalid progress" do
        assert_raises(ArgumentError) do
          ConstantAccelerationTravel.position_along_route(
            origin: @origin,
            destination: @destination,
            acceleration: @acceleration,
            progress: -0.1
          )
        end

        assert_raises(ArgumentError) do
          ConstantAccelerationTravel.position_along_route(
            origin: @origin,
            destination: @destination,
            acceleration: @acceleration,
            progress: 1.1
          )
        end
      end

      test "velocity_along_route at start is zero" do
        velocity = ConstantAccelerationTravel.velocity_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.0
        )

        assert_equal 0.0, velocity
      end

      test "velocity_along_route at end is zero" do
        velocity = ConstantAccelerationTravel.velocity_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 1.0
        )

        assert_equal 0.0, velocity
      end

      test "velocity_along_route at midpoint is maximum" do
        velocity = ConstantAccelerationTravel.velocity_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.5
        )

        # Convert m/s² to km/s² for expected calculation
        acceleration_km_s2 = @acceleration / 1000.0
        expected_max = Math.sqrt(acceleration_km_s2 * 1000)  # sqrt(0.01 * 1000) = sqrt(10)
        assert_in_delta expected_max, velocity, 0.01
      end

      test "velocity_along_route at 25% is half max" do
        velocity = ConstantAccelerationTravel.velocity_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.25
        )

        # Convert m/s² to km/s² for expected calculation
        acceleration_km_s2 = @acceleration / 1000.0
        max_velocity = Math.sqrt(acceleration_km_s2 * 1000)
        expected = max_velocity * 0.5
        assert_in_delta expected, velocity, 0.01
      end

      test "velocity_along_route at 75% is half max" do
        velocity = ConstantAccelerationTravel.velocity_along_route(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          progress: 0.75
        )

        # Convert m/s² to km/s² for expected calculation
        acceleration_km_s2 = @acceleration / 1000.0
        max_velocity = Math.sqrt(acceleration_km_s2 * 1000)
        expected = max_velocity * 0.5
        assert_in_delta expected, velocity, 0.01
      end

      test "max_velocity calculates correctly" do
        max_vel = ConstantAccelerationTravel.max_velocity(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration
        )

        # Convert m/s² to km/s² for expected calculation
        acceleration_km_s2 = @acceleration / 1000.0
        expected = Math.sqrt(acceleration_km_s2 * 1000)
        assert_in_delta expected, max_vel, 0.01
      end

      test "total_travel_time calculates correctly" do
        total_time = ConstantAccelerationTravel.total_travel_time(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration
        )

        # Convert m/s² to km/s² for expected calculation
        # t = 2 * sqrt(d / a) = 2 * sqrt(1000 / 0.01) = 2 * sqrt(100000) = 2 * 316.23
        acceleration_km_s2 = @acceleration / 1000.0
        expected = 2.0 * Math.sqrt(1000.0 / acceleration_km_s2)
        assert_in_delta expected, total_time, 0.01
      end

      test "phase_at_progress returns correct phases" do
        assert_equal :acceleration, ConstantAccelerationTravel.phase_at_progress(0.0)
        assert_equal :acceleration, ConstantAccelerationTravel.phase_at_progress(0.25)
        assert_equal :acceleration, ConstantAccelerationTravel.phase_at_progress(0.49)
        assert_equal :deceleration, ConstantAccelerationTravel.phase_at_progress(0.5)
        assert_equal :deceleration, ConstantAccelerationTravel.phase_at_progress(0.75)
        assert_equal :complete, ConstantAccelerationTravel.phase_at_progress(1.0)
      end

      test "progress_from_time calculates correctly" do
        progress = ConstantAccelerationTravel.progress_from_time(
          elapsed_time: 100,
          total_time: 200
        )

        assert_equal 0.5, progress
      end

      test "progress_from_time handles edge cases" do
        assert_equal 0.0, ConstantAccelerationTravel.progress_from_time(elapsed_time: 0, total_time: 100)
        assert_equal 0.0, ConstantAccelerationTravel.progress_from_time(elapsed_time: -10, total_time: 100)
        assert_equal 1.0, ConstantAccelerationTravel.progress_from_time(elapsed_time: 100, total_time: 100)
        assert_equal 1.0, ConstantAccelerationTravel.progress_from_time(elapsed_time: 150, total_time: 100)
      end

      test "position_at_time calculates correctly" do
        total_time = ConstantAccelerationTravel.total_travel_time(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration
        )

        # At halfway through time, should be at midpoint
        position = ConstantAccelerationTravel.position_at_time(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          elapsed_time: total_time / 2.0
        )

        assert_in_delta 500, position.point.x, 1.0
      end

      test "velocity_at_time calculates correctly" do
        total_time = ConstantAccelerationTravel.total_travel_time(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration
        )

        # At halfway through time, velocity should be max
        velocity = ConstantAccelerationTravel.velocity_at_time(
          origin: @origin,
          destination: @destination,
          acceleration: @acceleration,
          elapsed_time: total_time / 2.0
        )

        # Convert m/s² to km/s² for expected calculation
        acceleration_km_s2 = @acceleration / 1000.0
        expected_max = Math.sqrt(acceleration_km_s2 * 1000)
        assert_in_delta expected_max, velocity, 0.01
      end

      test "works with diagonal routes" do
        diagonal_dest = Position.from_cartesian(x: 600, y: 800)  # 1000 km away diagonally

        position = ConstantAccelerationTravel.position_along_route(
          origin: @origin,
          destination: diagonal_dest,
          acceleration: @acceleration,
          progress: 0.5
        )

        # Should be at midpoint
        assert_in_delta 300, position.point.x, 1.0
        assert_in_delta 400, position.point.y, 1.0
      end
    end
  end
end
