module SpaceTraders
  module Models
    class TripSolution < Sequel::Model
      include BaseMethods

      many_to_one :trip_calculation
      many_to_one :player_ship

      plugin :timestamps, update_on_create: false  # Only created_at

      def validate
        super
        validates_presence [
          :trip_calculation_id, :player_ship_id,
          :total_distance, :total_ticks, :fuel_required,
          :start_x, :start_y, :end_x, :end_y,
          :acceleration, :max_velocity,
          :acceleration_distance, :acceleration_time,
          :coast_distance, :coast_time,
          :deceleration_distance, :deceleration_time
        ]
        validates_min_value 0, :total_distance
        validates_min_value 0, :total_ticks
        validates_min_value 0, :fuel_required
        validates_min_value 0, :acceleration
        validates_min_value 0, :max_velocity
      end

      # Get start position as hash
      def start_position
        { x: start_x, y: start_y }
      end

      # Get end position as hash
      def end_position
        { x: end_x, y: end_y }
      end

      # Get acceleration profile summary
      def profile_summary
        {
          acceleration_distance: acceleration_distance,
          acceleration_time: acceleration_time,
          coast_distance: coast_distance,
          coast_time: coast_time,
          deceleration_distance: deceleration_distance,
          deceleration_time: deceleration_time,
          max_velocity: max_velocity
        }
      end

      # Total travel time in seconds
      def total_time
        acceleration_time + coast_time + deceleration_time
      end
    end
  end
end

# == Schema Information
#
# Table name: trip_solutions
#
#  id                    :integer, primary key, not null
#  trip_calculation_id   :integer, not null
#  player_ship_id        :integer, not null
#  total_distance        :integer, not null
#  total_ticks           :integer, not null
#  fuel_required         :float, not null
#  start_x               :integer, not null
#  start_y               :integer, not null
#  end_x                 :integer, not null
#  end_y                 :integer, not null
#  acceleration          :float, not null
#  max_velocity          :float, not null
#  acceleration_distance :integer, not null
#  acceleration_time     :float, not null
#  coast_distance        :integer, not null
#  coast_time            :float, not null
#  deceleration_distance :integer, not null
#  deceleration_time     :float, not null
#  created_at            :datetime, not null
#
# Indexes:
#  trip_solutions_player_ship_id_index (player_ship_id)
#  trip_solutions_trip_calculation_id_index (trip_calculation_id)
#  sqlite_autoindex_trip_solutions_1 UNIQUE (trip_calculation_id)
#
