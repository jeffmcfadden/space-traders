require "test_helper"

class PlayerShipEquipmentTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: player_ship_equipments
#
#  id             :integer          not null, primary key
#  equipment_type :string
#  slot_number    :integer
#  slot_type      :string
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  equipment_id   :integer
#  player_ship_id :integer          not null
#
# Indexes
#
#  index_player_ship_equipments_on_player_ship_id  (player_ship_id)
#
# Foreign Keys
#
#  player_ship_id  (player_ship_id => player_ships.id)
#
