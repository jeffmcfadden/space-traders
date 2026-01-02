require "test_helper"

class RouteTest < ActiveSupport::TestCase
  def setup
    @player = players(:one)
    @ship = player_ships(:one)

    # Calculate physics-correct values for 1000 km at 10 m/s²
    distance = 1000  # km
    acceleration = 10  # m/s²
    acceleration_km_s2 = acceleration / 1000.0  # Convert to km/s² for calculation
    total_time = 2.0 * Math.sqrt(distance / acceleration_km_s2)  # 632.456 seconds
    midpoint_time = total_time / 2.0  # 316.228 seconds
    max_velocity = Math.sqrt(acceleration_km_s2 * distance)  # 3.162 km/s

    # Create a route from origin (0,0) to destination (1000, 0)
    @route = Route.create!(
      player_ship: @ship,
      start_x: 0,
      start_y: 0,
      end_x: 1000,
      end_y: 0,
      start_time: 0,
      midpoint_time_offset: midpoint_time,
      end_time_offset: total_time,
      acceleration_rate: acceleration,
      max_velocity: max_velocity
    )

    @total_time = total_time
    @midpoint_time = midpoint_time
  end

  test "start_position returns Position object" do
    pos = @route.start_position

    assert_kind_of SpaceTraders::Physics::Position, pos
    assert_in_delta 0, pos.point.x, 0.1
    assert_in_delta 0, pos.point.y, 0.1
  end

  test "end_position returns Position object" do
    pos = @route.end_position

    assert_kind_of SpaceTraders::Physics::Position, pos
    assert_in_delta 1000, pos.point.x, 0.1
    assert_in_delta 0, pos.point.y, 0.1
  end

  test "midpoint_position returns halfway point" do
    pos = @route.midpoint_position

    assert_in_delta 500, pos.point.x, 1.0
    assert_in_delta 0, pos.point.y, 0.1
  end

  test "position_at_time at start returns origin" do
    pos = @route.position_at_time(0)

    assert_in_delta 0, pos.point.x, 0.1
  end

  test "position_at_time at end returns destination" do
    pos = @route.position_at_time(@total_time)

    assert_in_delta 1000, pos.point.x, 1.0
  end

  test "position_at_time at midpoint returns halfway" do
    pos = @route.position_at_time(@midpoint_time)

    assert_in_delta 500, pos.point.x, 5.0
  end

  test "position_at convenience method works" do
    pos = @route.position_at(@midpoint_time)

    assert_in_delta 500, pos.point.x, 5.0
  end

  test "velocity_at_time at start is zero" do
    vel = @route.velocity_at_time(0)

    assert_equal 0.0, vel
  end

  test "velocity_at_time at end is zero" do
    vel = @route.velocity_at_time(@total_time)

    assert_equal 0.0, vel
  end

  test "velocity_at_time at midpoint is maximum" do
    vel = @route.velocity_at_time(@midpoint_time)

    # Max velocity for 1000 km at 10 m/s² acceleration
    expected_max = Math.sqrt(0.01 * 1000)
    assert_in_delta expected_max, vel, 0.1
  end

  test "velocity_at convenience method works" do
    vel = @route.velocity_at(@midpoint_time)

    # Max velocity for 1000 km at 10 m/s² (0.01 km/s²)
    expected_max = Math.sqrt(0.01 * 1000)
    assert_in_delta expected_max, vel, 0.1
  end

  test "progress_at_time returns correct progress" do
    assert_equal 0.0, @route.progress_at_time(0)
    assert_in_delta 0.5, @route.progress_at_time(@midpoint_time), 0.01
    assert_equal 1.0, @route.progress_at_time(@total_time)
  end

  test "progress_at convenience method works" do
    assert_in_delta 0.5, @route.progress_at(@midpoint_time), 0.01
  end

  test "phase_at_time returns correct phases" do
    assert_equal :acceleration, @route.phase_at_time(0)
    assert_equal :acceleration, @route.phase_at_time(@midpoint_time - 50)
    assert_equal :deceleration, @route.phase_at_time(@midpoint_time)
    assert_equal :deceleration, @route.phase_at_time(@midpoint_time + 50)
    assert_equal :complete, @route.phase_at_time(@total_time)
  end

  test "complete_at_time? returns correct values" do
    assert_not @route.complete_at_time?(0)
    assert_not @route.complete_at_time?(@midpoint_time)
    assert_not @route.complete_at_time?(@total_time - 1)
    assert @route.complete_at_time?(@total_time)
    assert @route.complete_at_time?(@total_time + 50)
  end

  test "end_time calculates correctly" do
    # end_time should be start_time + end_time_offset
    expected = @route.start_time + @route.end_time_offset
    assert_equal expected, @route.end_time
  end

  test "midpoint_time calculates correctly" do
    # midpoint_time should be start_time + midpoint_time_offset
    expected = @route.start_time + @route.midpoint_time_offset
    assert_equal expected, @route.midpoint_time
  end
end

# == Schema Information
#
# Table name: routes
#
#  id                   :integer          not null, primary key
#  acceleration_rate    :float
#  end_tick_offset      :integer
#  end_x                :integer
#  end_y                :integer
#  max_velocity         :float
#  midpoint_time_offset :integer
#  start_tick           :integer
#  start_x              :integer
#  start_y              :integer
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  player_ship_id       :integer          not null
#
# Indexes
#
#  index_routes_on_player_ship_id  (player_ship_id)
#
# Foreign Keys
#
#  player_ship_id  (player_ship_id => player_ships.id)
#
