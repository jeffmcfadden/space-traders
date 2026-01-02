require_relative '../../lib/space_traders/physics/position'
require_relative '../../lib/space_traders/physics/point'

class Route < ApplicationRecord
  belongs_to :player_ship

  validates :player_ship_id, :start_x, :start_y, :end_x, :end_y,
            :start_tick, :midpoint_time_offset, :end_tick_offset,
            :acceleration_rate, :max_velocity, presence: true
  validates :start_tick, numericality: { greater_than_or_equal_to: 0 }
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

  # Time-based aliases for tick columns (database stores time values in seconds)
  def start_time
    start_tick
  end

  def start_time=(value)
    self.start_tick = value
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

    offset = time - start_time
    phase = phase_at_time(time)

    start_point = start_position.point
    end_point = end_position.point
    mid_point = midpoint_position.point

    case phase
    when :acceleration
      # Interpolate between start and midpoint
      progress = offset.to_f / midpoint_time_offset
      interpolate_position(start_point, mid_point, progress)
    when :deceleration
      # Interpolate between midpoint and end
      phase_offset = offset - midpoint_time_offset
      phase_duration = end_time_offset - midpoint_time_offset
      progress = phase_duration > 0 ? phase_offset.to_f / phase_duration : 1.0
      interpolate_position(mid_point, end_point, progress)
    end
  end

  # Calculate velocity at a given time
  # @param time [Numeric] The game time in seconds
  # @return [Float] Velocity in km/s
  def velocity_at_time(time)
    return 0.0 if time >= end_time
    return 0.0 if time < start_time

    offset = time - start_time
    phase = phase_at_time(time)

    case phase
    when :acceleration
      # v = a * t, but cap at max_velocity
      velocity = acceleration_rate * offset
      [velocity, max_velocity].min
    when :deceleration
      # Velocity decreases from max to zero
      phase_offset = offset - midpoint_time_offset
      phase_duration = end_time_offset - midpoint_time_offset
      progress = phase_duration > 0 ? phase_offset.to_f / phase_duration : 1.0
      max_velocity * (1.0 - progress)
    else
      0.0
    end
  end

  private

  # Interpolate between two points
  # @param point1 [Point] Start point
  # @param point2 [Point] End point
  # @param progress [Float] Progress from 0.0 to 1.0
  # @return [Position] Interpolated position
  def interpolate_position(point1, point2, progress)
    x = point1.x + (point2.x - point1.x) * progress
    y = point1.y + (point2.y - point1.y) * progress
    SpaceTraders::Physics::Position.from_cartesian(x: x, y: y)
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
