module SpaceTraders
  module Models
    class Route < Sequel::Model
      include BaseMethods

      many_to_one :player_ship

      def validate
        super
        validates_presence [
          :player_ship_id,
          :start_x, :start_y,
          :accel_end_x, :accel_end_y,
          :coast_end_x, :coast_end_y,
          :end_x, :end_y,
          :start_tick,
          :accel_end_tick_offset,
          :coast_end_tick_offset,
          :end_tick_offset,
          :acceleration_rate,
          :max_velocity,
          :fuel_required
        ]
        validates_min_value 0, :start_tick
        validates_min_value 0, :accel_end_tick_offset
        validates_min_value 0, :coast_end_tick_offset
        validates_min_value 0, :end_tick_offset
        validates_min_value 0, :acceleration_rate
        validates_min_value 0, :max_velocity
        validates_min_value 0, :fuel_required

        # Ensure tick offsets are in logical order
        if accel_end_tick_offset && coast_end_tick_offset && accel_end_tick_offset > coast_end_tick_offset
          errors.add(:accel_end_tick_offset, "must be <= coast_end_tick_offset")
        end

        if coast_end_tick_offset && end_tick_offset && coast_end_tick_offset > end_tick_offset
          errors.add(:coast_end_tick_offset, "must be <= end_tick_offset")
        end
      end

      # Get start position as hash
      def start_position
        { x: start_x, y: start_y }
      end

      # Get acceleration end position as hash
      def accel_end_position
        { x: accel_end_x, y: accel_end_y }
      end

      # Get coast end position as hash
      def coast_end_position
        { x: coast_end_x, y: coast_end_y }
      end

      # Get end position as hash
      def end_position
        { x: end_x, y: end_y }
      end

      # Calculate absolute tick when route ends
      def end_tick
        start_tick + end_tick_offset
      end

      # Calculate absolute tick when acceleration phase ends
      def accel_end_tick
        start_tick + accel_end_tick_offset
      end

      # Calculate absolute tick when coast phase ends
      def coast_end_tick
        start_tick + coast_end_tick_offset
      end

      # Check if route is complete at given tick
      def complete_at_tick?(tick)
        tick >= end_tick
      end

      # Determine which phase the route is in at a given tick
      # @param tick [Integer] The game tick to check
      # @return [Symbol] :acceleration, :coast, :deceleration, or :complete
      def phase_at_tick(tick)
        return :complete if tick >= end_tick

        offset = tick - start_tick

        if offset < accel_end_tick_offset
          :acceleration
        elsif offset < coast_end_tick_offset
          :coast
        else
          :deceleration
        end
      end

      # Calculate position at a given tick using linear interpolation
      # @param tick [Integer] The game tick
      # @return [Hash] { x: Integer, y: Integer } position in km
      def position_at_tick(tick)
        return end_position if tick >= end_tick
        return start_position if tick <= start_tick

        offset = tick - start_tick
        phase = phase_at_tick(tick)

        case phase
        when :acceleration
          # Interpolate between start and accel_end
          progress = offset.to_f / accel_end_tick_offset
          interpolate_position(start_position, accel_end_position, progress)
        when :coast
          # Interpolate between accel_end and coast_end
          phase_offset = offset - accel_end_tick_offset
          phase_duration = coast_end_tick_offset - accel_end_tick_offset
          progress = phase_duration > 0 ? phase_offset.to_f / phase_duration : 1.0
          interpolate_position(accel_end_position, coast_end_position, progress)
        when :deceleration
          # Interpolate between coast_end and end
          phase_offset = offset - coast_end_tick_offset
          phase_duration = end_tick_offset - coast_end_tick_offset
          progress = phase_duration > 0 ? phase_offset.to_f / phase_duration : 1.0
          interpolate_position(coast_end_position, end_position, progress)
        end
      end

      # Calculate velocity at a given tick
      # @param tick [Integer] The game tick
      # @return [Float] Velocity in km/s
      def velocity_at_tick(tick)
        return 0.0 if tick >= end_tick
        return 0.0 if tick < start_tick

        offset = tick - start_tick
        phase = phase_at_tick(tick)

        case phase
        when :acceleration
          # v = a * t, but cap at max_velocity
          velocity = acceleration_rate * offset
          [velocity, max_velocity].min
        when :coast
          # Constant velocity at max
          max_velocity
        when :deceleration
          # Velocity decreases from max to zero
          phase_offset = offset - coast_end_tick_offset
          phase_duration = end_tick_offset - coast_end_tick_offset
          progress = phase_duration > 0 ? phase_offset.to_f / phase_duration : 1.0
          max_velocity * (1.0 - progress)
        else
          0.0
        end
      end

      private

      # Interpolate between two positions
      # @param pos1 [Hash] Start position { x: Integer, y: Integer }
      # @param pos2 [Hash] End position { x: Integer, y: Integer }
      # @param progress [Float] Progress from 0.0 to 1.0
      # @return [Hash] Interpolated position { x: Integer, y: Integer }
      def interpolate_position(pos1, pos2, progress)
        {
          x: (pos1[:x] + (pos2[:x] - pos1[:x]) * progress).round,
          y: (pos1[:y] + (pos2[:y] - pos1[:y]) * progress).round
        }
      end
    end
  end
end

# == Schema Information
#
# Table name: routes
#
#  id                    :integer, primary key, not null
#  player_ship_id        :integer, not null
#  start_x               :integer, not null
#  start_y               :integer, not null
#  accel_end_x           :integer, not null
#  accel_end_y           :integer, not null
#  coast_end_x           :integer, not null
#  coast_end_y           :integer, not null
#  end_x                 :integer, not null
#  end_y                 :integer, not null
#  start_tick            :integer, not null
#  accel_end_tick_offset :integer, not null
#  coast_end_tick_offset :integer, not null
#  end_tick_offset       :integer, not null
#  acceleration_rate     :float, not null
#  max_velocity          :float, not null
#  fuel_required         :float, not null
#  created_at            :datetime, not null
#  updated_at            :datetime, not null
#
# Indexes:
#  routes_start_tick_index (start_tick)
#  routes_player_ship_id_index (player_ship_id)
#
