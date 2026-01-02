require_relative '../../lib/space_traders/physics/position'
require_relative '../../lib/space_traders/physics/point'
require_relative '../../lib/space_traders/physics/orbit'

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

  # Get the orbit of this celestial object
  # @return [Orbit] The orbit around its parent (or stationary orbit for stars)
  def orbit
    if orbital_radius && angular_velocity
      SpaceTraders::Physics::Orbit.new(
        radius: orbital_radius,
        angular_velocity: angular_velocity
      )
    else
      SpaceTraders::Physics::Orbit.stationary
    end
  end

  # Calculate absolute position (accounting for parent orbits)
  # @return [Position] Absolute position in polar coordinates
  def absolute_position
    if parent
      # Get parent's position and convert to Point for vector addition
      parent_pos = parent.absolute_position.point
      # Calculate our position relative to parent using the orbit
      relative_pos = orbit.position_at(angle: orbital_angle).point
      # Add positions in Cartesian space
      absolute_point = parent_pos + relative_pos
      # Convert back to Position
      SpaceTraders::Physics::Position.from_point(absolute_point)
    else
      # No parent, so our orbital coordinates are absolute
      orbit.position_at(angle: orbital_angle)
    end
  end
  alias_method :position, :absolute_position

  # Predict position after given seconds (accounting for orbital motion)
  # @param seconds [Numeric] Time in seconds
  # @return [Position] Predicted absolute position
  def position_in(seconds)
    if parent
      # Get parent's future position and convert to Point for vector addition
      parent_pos = parent.position_in(seconds).point
      # Calculate our position relative to parent at future time using the orbit
      relative_pos = orbit.position_after_time(
        current_angle: orbital_angle,
        seconds: seconds
      ).point
      # Add positions in Cartesian space
      absolute_point = parent_pos + relative_pos
      # Convert back to Position
      SpaceTraders::Physics::Position.from_point(absolute_point)
    else
      # No parent, so our orbital coordinates are absolute
      orbit.position_after_time(current_angle: orbital_angle, seconds: seconds)
    end
  end

  # Update orbital position after elapsed time
  # @param seconds [Numeric] Time elapsed in seconds (defaults to 1 for backward compatibility)
  def update_orbital_position!(seconds = 1)
    displacement = orbit.angular_displacement(seconds: seconds)
    new_angle = (orbital_angle + displacement) % (2 * Math::PI)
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
