module SpaceTraders
  module Models
    class PlayerShip < Sequel::Model
      include BaseMethods
      VALID_STATES = %w[orbiting traveling mining docked jumping].freeze

      many_to_one :player
      many_to_one :ship
      many_to_one :current_location, class: :'SpaceTraders::Models::CelestialObject'
      many_to_one :destination, class: :'SpaceTraders::Models::CelestialObject'
      one_to_many :equipment, key: :player_ship_id, class: :'SpaceTraders::Models::PlayerShipEquipment'
      one_to_many :cargo, key: :player_ship_id, class: :'SpaceTraders::Models::PlayerShipCargo'
      one_to_many :routes, key: :player_ship_id, class: :'SpaceTraders::Models::Route'

      def validate
        super
        validates_presence [:player_id, :ship_id, :current_location_id, :name, :state, :hull_health]
        validates_includes VALID_STATES, :state
        validates_min_value 0, :hull_health
        validates_min_value 0, :fuel

        # Validate travel state
        if state == "traveling"
          validates_presence [:destination_id, :arrival_tick]
        end

        # Validate hull health doesn't exceed max
        if ship && hull_health > ship.max_hull_health
          errors.add(:hull_health, "cannot exceed max hull health")
        end
      end

      # State checks
      def orbiting?
        state == "orbiting"
      end

      def traveling?
        state == "traveling"
      end

      def mining?
        state == "mining"
      end

      def docked?
        state == "docked"
      end

      def jumping?
        state == "jumping"
      end

      # Calculate total cargo mass
      def cargo_mass
        result = cargo_dataset.sum(0.0) do |c|
          if c.cargo_type == "Resource"
            resource = Resource[c.cargo_id]
            resource ? resource.mass_per_unit * c.quantity : 0
          else
            item = Item[c.cargo_id]
            item ? item.mass * c.quantity : 0
          end
        end
        result || 0.0
      end

      # Calculate total cargo volume
      def cargo_volume
        result = cargo_dataset.sum(0.0) do |c|
          if c.cargo_type == "Resource"
            resource = Resource[c.cargo_id]
            resource ? resource.volume_per_unit * c.quantity : 0
          else
            item = Item[c.cargo_id]
            item ? item.volume * c.quantity : 0
          end
        end
        result || 0.0
      end

      # Check if cargo has space
      def has_cargo_space?(mass, volume)
        (cargo_mass + mass) <= ship.cargo_capacity_mass &&
          (cargo_volume + volume) <= ship.cargo_capacity_volume
      end

      # Calculate total ship mass (for physics)
      def total_mass
        base = ship.base_mass
        engines_mass = equipment_dataset.where(slot_type: "engine").sum(0.0) do |eq|
          Engine[eq.equipment_id]&.mass || 0
        end
        armor_mass = equipment_dataset.where(slot_type: "armor").sum(0.0) do |eq|
          Armor[eq.equipment_id]&.mass || 0
        end
        base + engines_mass + armor_mass + cargo_mass + fuel
      end

      # Get installed engines
      def engines
        equipment_dataset.where(slot_type: "engine").map do |eq|
          Engine[eq.equipment_id]
        end.compact
      end

      # Get installed armor
      def armors
        equipment_dataset.where(slot_type: "armor").map do |eq|
          Armor[eq.equipment_id]
        end.compact
      end

      # Calculate total thrust
      def total_thrust
        engines.sum(&:thrust)
      end
    end
  end
end

# == Schema Information
#
# Table name: player_ships
#
#  id                  :integer, primary key, not null
#  player_id           :integer, not null
#  ship_id             :integer, not null
#  current_location_id :integer, not null
#  name                :string, not null
#  state               :string, not null, default: 'orbiting'
#  destination_id      :integer
#  arrival_tick        :integer
#  orbital_angle       :float
#  hull_health         :float, not null
#  fuel                :float, not null, default: 0.0
#  created_at          :datetime, not null
#  updated_at          :datetime, not null
#
# Indexes:
#  player_ships_arrival_tick_index (arrival_tick)
#  player_ships_state_index (state)
#  player_ships_current_location_id_index (current_location_id)
#  player_ships_ship_id_index (ship_id)
#  player_ships_player_id_index (player_id)
#
