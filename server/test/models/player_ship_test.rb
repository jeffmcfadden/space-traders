require "test_helper"

class PlayerShipTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: player_ships
#
#  id                  :integer          not null, primary key
#  arrival_tick        :integer
#  fuel                :float
#  hull_health         :float
#  name                :string
#  orbital_angle       :float
#  state               :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  current_location_id :integer
#  destination_id      :integer
#  player_id           :integer          not null
#  ship_id             :integer          not null
#
# Indexes
#
#  index_player_ships_on_player_id  (player_id)
#  index_player_ships_on_ship_id    (ship_id)
#
# Foreign Keys
#
#  player_id  (player_id => players.id)
#  ship_id    (ship_id => ships.id)
#
