require "test_helper"

class GameStateTest < ActiveSupport::TestCase
  test "instance creates singleton with default values" do
    GameState.destroy_all
    game_state = GameState.instance

    assert_equal 0.0, game_state.current_time
    assert_equal "stopped", game_state.status
  end

  test "tick! advances time by given seconds" do
    game_state = GameState.instance
    initial_time = game_state.current_time

    game_state.tick!(5.0)

    assert_equal initial_time + 5.0, game_state.current_time
  end

  test "tick! defaults to 1 second" do
    game_state = GameState.instance
    initial_time = game_state.current_time

    game_state.tick!

    assert_equal initial_time + 1.0, game_state.current_time
  end

  test "validates current_time is present" do
    game_state = GameState.new(status: "stopped")
    game_state.current_time = nil

    assert_not game_state.valid?
    assert_includes game_state.errors[:current_time], "can't be blank"
  end

  test "validates current_time is non-negative" do
    game_state = GameState.new(status: "stopped", current_time: -1.0)

    assert_not game_state.valid?
    assert_includes game_state.errors[:current_time], "must be greater than or equal to 0"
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
