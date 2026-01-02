class GameState < ApplicationRecord
  VALID_STATUSES = %w[stopped running paused].freeze

  validates :current_tick, :tick_rate, :status, presence: true
  validates :status, inclusion: { in: VALID_STATUSES }
  validates :current_tick, numericality: { greater_than_or_equal_to: 0 }
  validates :tick_rate, numericality: { greater_than_or_equal_to: 0.1 }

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

  # Get current game time in seconds
  # Converts the tick counter to seconds using the tick_rate
  # @return [Float] Current game time in seconds
  def current_time
    current_tick * tick_rate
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
#  current_tick :integer          default(0), not null
#  paused_at    :datetime
#  started_at   :datetime
#  status       :string           default("stopped"), not null
#  tick_rate    :float            default(1.0), not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#
# Indexes
#
#  index_game_states_on_status  (status)
#
