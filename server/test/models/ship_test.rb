require "test_helper"

class ShipTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: ships
#
#  id                    :integer          not null, primary key
#  armor_slots           :integer
#  base_mass             :float
#  base_price            :decimal(, )
#  cargo_capacity_mass   :float
#  cargo_capacity_volume :float
#  engine_slots          :integer
#  max_acceleration      :float
#  max_hull_health       :float
#  mining_rig_slots      :integer
#  name                  :string
#  ship_class            :string
#  weapon_slots          :integer
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#
