module SpaceTraders
  module Models
    class PlayerShipEquipment < Sequel::Model(:player_ship_equipment)
      include BaseMethods
      VALID_SLOT_TYPES = %w[engine armor weapon mining_rig].freeze
      VALID_EQUIPMENT_TYPES = %w[Engine Armor Item].freeze

      many_to_one :player_ship

      def validate
        super
        validates_presence [:player_ship_id, :slot_type, :slot_number, :equipment_type, :equipment_id]
        validates_includes VALID_SLOT_TYPES, :slot_type
        validates_includes VALID_EQUIPMENT_TYPES, :equipment_type
        validates_min_value 1, :slot_number

        # Validate equipment exists
        case equipment_type
        when "Engine"
          errors.add(:equipment_id, "engine not found") unless Engine[equipment_id]
        when "Armor"
          errors.add(:equipment_id, "armor not found") unless Armor[equipment_id]
        when "Item"
          errors.add(:equipment_id, "item not found") unless Item[equipment_id]
        end

        # Validate slot number doesn't exceed ship's slots
        if player_ship
          max_slots = case slot_type
                     when "engine" then player_ship.ship.engine_slots
                     when "armor" then player_ship.ship.armor_slots
                     when "weapon" then player_ship.ship.weapon_slots
                     when "mining_rig" then player_ship.ship.mining_rig_slots
                     end

          if slot_number > max_slots
            errors.add(:slot_number, "exceeds ship's #{slot_type} slots (#{max_slots})")
          end
        end
      end

      # Get the actual equipment object
      def equipment
        case equipment_type
        when "Engine" then Engine[equipment_id]
        when "Armor" then Armor[equipment_id]
        when "Item" then Item[equipment_id]
        end
      end
    end
  end
end

# == Schema Information
#
# Table name: player_ship_equipment
#
#  id             :integer, primary key, not null
#  player_ship_id :integer, not null
#  slot_type      :string, not null
#  slot_number    :integer, not null
#  equipment_type :string, not null
#  equipment_id   :integer, not null
#  current_health :float
#  created_at     :datetime, not null
#  updated_at     :datetime, not null
#
# Indexes:
#  player_ship_equipment_equipment_type_equipment_id_index (equipment_type, equipment_id)
#  unique_ship_slot UNIQUE (player_ship_id, slot_type, slot_number)
#  player_ship_equipment_player_ship_id_index (player_ship_id)
#
