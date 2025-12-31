module SpaceTraders
  module Models
    class TripCalculation < Sequel::Model
      include BaseMethods

      VALID_STATUSES = %w[pending calculating completed failed].freeze

      many_to_one :player_ship
      many_to_one :destination, class: :CelestialObject
      one_to_one :trip_solution

      def validate
        super
        validates_presence [:player_ship_id, :destination_id, :status]
        validates_includes VALID_STATUSES, :status
        validates_min_value 0, :coast_distance if coast_distance
      end

      # Mark as calculating
      def mark_calculating!
        update(status: "calculating")
      end

      # Mark as completed
      def mark_completed!
        update(status: "completed")
      end

      # Mark as failed with error
      def mark_failed!(error)
        update(status: "failed", error_message: error)
      end

      # Check status
      def pending?
        status == "pending"
      end

      def calculating?
        status == "calculating"
      end

      def completed?
        status == "completed"
      end

      def failed?
        status == "failed"
      end
    end
  end
end

# == Schema Information
#
# Table name: trip_calculations
#
#  id             :integer, primary key, not null
#  player_ship_id :integer, not null
#  destination_id :integer, not null
#  status         :string, not null, default: 'pending'
#  coast_distance :integer, default: 0
#  error_message  :string
#  created_at     :datetime, not null
#  updated_at     :datetime, not null
#
# Indexes:
#  trip_calculations_player_ship_id_index (player_ship_id)
#  trip_calculations_status_index (status)
#  trip_calculations_created_at_index (created_at)
#
