module SpaceTraders
  module Models
    class PlayerShipCargo < Sequel::Model(:player_ship_cargo)
      include BaseMethods
      VALID_CARGO_TYPES = %w[Resource Item].freeze

      many_to_one :player_ship

      def validate
        super
        validates_presence [:player_ship_id, :cargo_type, :cargo_id, :quantity]
        validates_includes VALID_CARGO_TYPES, :cargo_type
        validates_min_value 1, :quantity

        # Validate cargo item exists
        case cargo_type
        when "Resource"
          errors.add(:cargo_id, "resource not found") unless Resource[cargo_id]
        when "Item"
          errors.add(:cargo_id, "item not found") unless Item[cargo_id]
        end
      end

      # Get the actual cargo object
      def cargo_item
        case cargo_type
        when "Resource" then Resource[cargo_id]
        when "Item" then Item[cargo_id]
        end
      end

      # Calculate mass of this cargo
      def cargo_mass
        item = cargo_item
        return 0 unless item

        if cargo_type == "Resource"
          item.mass_per_unit * quantity
        else
          item.mass * quantity
        end
      end

      # Calculate volume of this cargo
      def cargo_volume
        item = cargo_item
        return 0 unless item

        if cargo_type == "Resource"
          item.volume_per_unit * quantity
        else
          item.volume * quantity
        end
      end
    end
  end
end

# == Schema Information
#
# Table name: player_ship_cargo
#
#  id             :integer, primary key, not null
#  player_ship_id :integer, not null
#  cargo_type     :string, not null
#  cargo_id       :integer, not null
#  quantity       :integer, not null, default: 1
#  created_at     :datetime, not null
#  updated_at     :datetime, not null
#
# Indexes:
#  player_ship_cargo_cargo_type_cargo_id_index (cargo_type, cargo_id)
#  unique_ship_cargo UNIQUE (player_ship_id, cargo_type, cargo_id)
#  player_ship_cargo_player_ship_id_index (player_ship_id)
#
