module SpaceTraders
  module Models
    class GameState < Sequel::Model
      include BaseMethods
      VALID_STATUSES = %w[stopped running paused].freeze

      def validate
        super
        validates_presence [:current_tick, :tick_rate, :status]
        validates_includes VALID_STATUSES, :status
        validates_min_value 0, :current_tick
        validates_min_value 0.1, :tick_rate
      end

      # Get the singleton instance
      def self.instance
        first || create(
          current_tick: 0,
          tick_rate: 1.0,
          status: "stopped"
        )
      end

      # Increment tick
      def tick!
        update(current_tick: current_tick + 1)
      end

      # Start the game
      def start!
        update(status: "running", started_at: Time.now)
      end

      # Pause the game
      def pause!
        update(status: "paused", paused_at: Time.now)
      end

      # Stop the game
      def stop!
        update(status: "stopped")
      end

      def running?
        status == "running"
      end

      def paused?
        status == "paused"
      end

      def stopped?
        status == "stopped"
      end
    end
  end
end

# == Schema Information
#
# Table name: game_states
#
#  id           :integer, primary key, not null
#  current_tick :integer, not null, default: 0
#  tick_rate    :float, not null, default: 1.0
#  started_at   :datetime
#  paused_at    :datetime
#  status       :string, not null, default: 'stopped'
#  created_at   :datetime, not null
#  updated_at   :datetime, not null
#
# Indexes:
#  game_states_status_index (status)
#
