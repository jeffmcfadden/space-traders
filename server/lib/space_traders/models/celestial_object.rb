module SpaceTraders
  module Models
    class CelestialObject < Sequel::Model
      include BaseMethods
      VALID_TYPES = %w[star planet moon asteroid station gate].freeze

      many_to_one :star_system
      many_to_one :parent, class: self
      one_to_many :children, key: :parent_id, class: self
      one_to_many :player_ships, key: :current_location_id
      one_to_one :market
      many_to_one :gate_destination, class: self, key: :gate_destination_id

      def validate
        super
        validates_presence [:star_system_id, :name, :type]
        validates_includes VALID_TYPES, :type
        validates_min_value 0, :orbital_radius

        # Validate orbital_angle is in [0, 2π]
        if orbital_angle && (orbital_angle < 0 || orbital_angle > 2 * Math::PI)
          errors.add(:orbital_angle, "must be between 0 and 2π")
        end
      end

      def star?
        type == "star"
      end

      def planet?
        type == "planet"
      end

      def moon?
        type == "moon"
      end

      def asteroid?
        type == "asteroid"
      end

      def station?
        type == "station"
      end

      def gate?
        type == "gate"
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
  end
end

# == Schema Information
#
# Table name: celestial_objects
#
#  id                  :integer, primary key, not null
#  star_system_id      :integer, not null
#  parent_id           :integer
#  name                :string, not null
#  type                :string, not null
#  description         :string
#  orbital_radius      :integer, not null, default: 0
#  orbital_angle       :float, not null, default: 0.0
#  angular_velocity    :float, not null, default: 0.0
#  mass                :float
#  radius              :integer
#  mineable            :boolean, default: 0
#  gate_destination_id :integer
#  created_at          :datetime, not null
#  updated_at          :datetime, not null
#
# Indexes:
#  celestial_objects_star_system_id_name_index UNIQUE (star_system_id, name)
#  celestial_objects_type_index (type)
#  celestial_objects_parent_id_index (parent_id)
#  celestial_objects_star_system_id_index (star_system_id)
#
