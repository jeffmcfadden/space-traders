require_relative '../../lib/space_traders/physics/position'
require_relative '../../lib/space_traders/physics/point'
require_relative '../../lib/space_traders/physics/constant_acceleration_travel'

class Route < ApplicationRecord
  belongs_to :player_ship

  validates :player_ship_id, :start_x, :start_y, :end_x, :end_y,
            :start_time, :midpoint_time_offset, :end_tick_offset,
            :acceleration_rate, :max_velocity, presence: true
  validates :start_time, numericality: { greater_than_or_equal_to: 0 }
  validates :midpoint_time_offset, numericality: { greater_than_or_equal_to: 0 }
  validates :end_tick_offset, numericality: { greater_than_or_equal_to: 0 }
  validates :acceleration_rate, numericality: { greater_than_or_equal_to: 0 }
  validates :max_velocity, numericality: { greater_than_or_equal_to: 0 }
  validate :time_offsets_in_logical_order

  def time_offsets_in_logical_order
    if midpoint_time_offset && end_tick_offset && midpoint_time_offset > end_tick_offset
      errors.add(:midpoint_time_offset, "must be <= end_tick_offset")
    end
  end

  def midpoint_time
    start_time + midpoint_time_offset
  end

  def end_time_offset
    end_tick_offset
  end

  def end_time_offset=(value)
    self.end_tick_offset = value
  end

  def end_time
    start_time + end_time_offset
  end

  # Get start position as Position object
  def start_position
    SpaceTraders::Physics::Position.from_cartesian(x: start_x, y: start_y)
  end

  # Get end position as Position object
  def end_position
    SpaceTraders::Physics::Position.from_cartesian(x: end_x, y: end_y)
  end

  # Calculate midpoint position (where acceleration ends and deceleration begins)
  def midpoint_position
    # For symmetric profile, midpoint is exactly halfway between start and end
    start_point = start_position.point
    end_point = end_position.point

    mid_x = (start_point.x + end_point.x) / 2.0
    mid_y = (start_point.y + end_point.y) / 2.0

    SpaceTraders::Physics::Position.from_cartesian(x: mid_x, y: mid_y)
  end

  # Check if route is complete at given time
  # @param time [Numeric] The game time in seconds
  # @return [Boolean]
  def complete_at_time?(time)
    time >= end_time
  end

  # Determine which phase the route is in at a given time
  # @param time [Numeric] The game time in seconds to check
  # @return [Symbol] :acceleration, :deceleration, or :complete
  def phase_at_time(time)
    return :complete if time >= end_time

    offset = time - start_time

    if offset < midpoint_time_offset
      :acceleration
    else
      :deceleration
    end
  end

  # Calculate position at a given time
  # @param time [Numeric] The game time in seconds
  # @return [Position] Position object
  def position_at_time(time)
    return end_position if time >= end_time
    return start_position if time <= start_time

    elapsed_time = time - start_time

    SpaceTraders::Physics::ConstantAccelerationTravel.position_at_time(
      origin: start_position,
      destination: end_position,
      acceleration: acceleration_rate,
      elapsed_time: elapsed_time
    )
  end

  # Calculate velocity at a given time
  # @param time [Numeric] The game time in seconds
  # @return [Float] Velocity in km/s
  def velocity_at_time(time)
    return 0.0 if time >= end_time
    return 0.0 if time < start_time

    elapsed_time = time - start_time

    SpaceTraders::Physics::ConstantAccelerationTravel.velocity_at_time(
      origin: start_position,
      destination: end_position,
      acceleration: acceleration_rate,
      elapsed_time: elapsed_time
    )
  end

  # Convenience alias for position_at_time
  # @param seconds [Numeric] The game time in seconds
  # @return [Position] Position object
  def position_at(seconds)
    position_at_time(seconds)
  end

  # Convenience alias for velocity_at_time
  # @param seconds [Numeric] The game time in seconds
  # @return [Float] Velocity in km/s
  def velocity_at(seconds)
    velocity_at_time(seconds)
  end

  # Calculate progress along route at given time
  # @param time [Numeric] The game time in seconds
  # @return [Float] Progress from 0.0 to 1.0
  def progress_at_time(time)
    return 0.0 if time <= start_time
    return 1.0 if time >= end_time

    elapsed_time = time - start_time
    total_time = end_time_offset

    SpaceTraders::Physics::ConstantAccelerationTravel.progress_from_time(
      elapsed_time: elapsed_time,
      total_time: total_time
    )
  end

  # Convenience alias for progress_at_time
  # @param seconds [Numeric] The game time in seconds
  # @return [Float] Progress from 0.0 to 1.0
  def progress_at(seconds)
    progress_at_time(seconds)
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
