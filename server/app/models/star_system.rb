class StarSystem < ApplicationRecord
  has_many :celestial_objects, dependent: :destroy
end

# == Schema Information
#
# Table name: star_systems
#
#  id          :integer          not null, primary key
#  description :string
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
