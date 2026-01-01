require "test_helper"

class RouteTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: routes
#
#  id                    :integer          not null, primary key
#  accel_end_tick_offset :integer
#  accel_end_x           :integer
#  accel_end_y           :integer
#  acceleration_rate     :float
#  coast_end_tick_offset :integer
#  coast_end_x           :integer
#  coast_end_y           :integer
#  end_tick_offset       :integer
#  end_x                 :integer
#  end_y                 :integer
#  fuel_required         :float
#  max_velocity          :float
#  start_tick            :integer
#  start_x               :integer
#  start_y               :integer
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  player_ship_id        :integer          not null
#
# Indexes
#
#  index_routes_on_player_ship_id  (player_ship_id)
#
# Foreign Keys
#
#  player_ship_id  (player_ship_id => player_ships.id)
#
