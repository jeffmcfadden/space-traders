class GameState < ApplicationRecord
  VALID_STATUSES = %w[stopped running paused].freeze

  validates :current_time, :status, presence: true
  validates :status, inclusion: { in: VALID_STATUSES }
  validates :current_time, numericality: { greater_than_or_equal_to: 0 }

  # Get the singleton instance
  def self.instance
    first || create(
      current_time: 0.0,
      status: "stopped"
    )
  end

  # Advance time by given number of seconds
  # @param seconds [Numeric] Number of seconds to advance (default: 1)
  def tick!(seconds = 1)
    update(current_time: current_time + seconds)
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

# == Schema Information
#
# Table name: game_states
#
#  id           :integer          not null, primary key
#  current_time :float            default(0.0), not null
#  paused_at    :datetime
#  started_at   :datetime
#  status       :string           default("stopped"), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_game_states_on_status  (status)
#
