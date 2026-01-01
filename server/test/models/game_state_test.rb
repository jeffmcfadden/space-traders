require "test_helper"

class GameStateTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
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
