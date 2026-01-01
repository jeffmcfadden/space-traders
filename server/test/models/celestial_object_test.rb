require "test_helper"

class CelestialObjectTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: celestial_objects
#
#  id               :integer          not null, primary key
#  angular_velocity :float
#  celestial_type   :string
#  description      :string
#  mass             :float
#  mineable         :boolean
#  name             :string
#  orbital_angle    :float
#  orbital_radius   :integer
#  radius           :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  star_system_id   :integer          not null
#
# Indexes
#
#  index_celestial_objects_on_star_system_id  (star_system_id)
#
# Foreign Keys
#
#  star_system_id  (star_system_id => star_systems.id)
#
