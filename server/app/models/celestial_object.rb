class CelestialObject < ApplicationRecord
  VALID_TYPES = %w[star planet moon asteroid station gate].freeze

  belongs_to :star_system
  belongs_to :parent, class_name: 'CelestialObject', optional: true
  has_many :children, class_name: 'CelestialObject', foreign_key: :parent_id
  has_many :player_ships, foreign_key: :current_location_id
  belongs_to :gate_destination, class_name: 'CelestialObject', optional: true, foreign_key: :gate_destination_id

  validates :star_system_id, :name, :celestial_type, presence: true
  validates :celestial_type, inclusion: { in: VALID_TYPES }
  validates :orbital_radius, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :orbital_angle_in_range

  def orbital_angle_in_range
    if orbital_angle && (orbital_angle < 0 || orbital_angle > 2 * Math::PI)
      errors.add(:orbital_angle, "must be between 0 and 2π")
    end
  end

  def star?
    celestial_type == "star"
  end

  def planet?
    celestial_type == "planet"
  end

  def moon?
    celestial_type == "moon"
  end

  def asteroid?
    celestial_type == "asteroid"
  end

  def station?
    celestial_type == "station"
  end

  def gate?
    celestial_type == "gate"
  end

  # Calculate absolute position (accounting for parent orbits)
  # Returns integer coordinates (km precision)
  def absolute_position
    if parent
      parent_pos = parent.absolute_position
      # Add this object's position relative to parent (rounded to km)
      {
        x: (parent_pos[:x] + orbital_radius * Math.cos(orbital_angle)).round,
        y: (parent_pos[:y] + orbital_radius * Math.sin(orbital_angle)).round
      }
    else
      # Root object (star)
      {
        x: (orbital_radius * Math.cos(orbital_angle)).round,
        y: (orbital_radius * Math.sin(orbital_angle)).round
      }
    end
  end

  # Update orbital position
  def update_orbital_position!(ticks = 1)
    new_angle = (orbital_angle + angular_velocity * ticks) % (2 * Math::PI)
    update(orbital_angle: new_angle)
  end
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
