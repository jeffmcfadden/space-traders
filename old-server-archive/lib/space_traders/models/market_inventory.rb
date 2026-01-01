module SpaceTraders
  module Models
    class MarketInventory < Sequel::Model(:market_inventory)
      include BaseMethods
      VALID_ITEM_TYPES = %w[Resource Item Ship Engine Armor].freeze

      many_to_one :market

      def validate
        super
        validates_presence [:market_id, :item_type, :item_id, :buy_price, :sell_price]
        validates_includes VALID_ITEM_TYPES, :item_type
        validates_min_value 0, :buy_price
        validates_min_value 0, :sell_price
        validates_min_value 0, :current_quantity
        validates_min_value 0, :min_quantity
        validates_min_value 0, :max_quantity

        # Validate item exists
        case item_type
        when "Resource"
          errors.add(:item_id, "resource not found") unless Resource[item_id]
        when "Item"
          errors.add(:item_id, "item not found") unless Item[item_id]
        when "Ship"
          errors.add(:item_id, "ship not found") unless Ship[item_id]
        when "Engine"
          errors.add(:item_id, "engine not found") unless Engine[item_id]
        when "Armor"
          errors.add(:item_id, "armor not found") unless Armor[item_id]
        end
      end

      # Get the actual item
      def item
        case item_type
        when "Resource" then Resource[item_id]
        when "Item" then Item[item_id]
        when "Ship" then Ship[item_id]
        when "Engine" then Engine[item_id]
        when "Armor" then Armor[item_id]
        end
      end

      # Check if in stock
      def in_stock?
        current_quantity > 0
      end

      # Check if can accept more
      def can_accept?(quantity = 1)
        (current_quantity + quantity) <= max_quantity
      end

      # Add to inventory
      def add_quantity(amount)
        new_qty = [current_quantity + amount, max_quantity].min
        update(current_quantity: new_qty)
      end

      # Remove from inventory
      def remove_quantity(amount)
        raise ArgumentError, "Insufficient quantity" if current_quantity < amount
        update(current_quantity: current_quantity - amount)
      end
    end
  end
end

# == Schema Information
#
# Table name: market_inventory
#
#  id               :integer, primary key, not null
#  market_id        :integer, not null
#  item_type        :string, not null
#  item_id          :integer, not null
#  buy_price        :decimal, not null
#  sell_price       :decimal, not null
#  current_quantity :integer, not null, default: 0
#  min_quantity     :integer, not null, default: 0
#  max_quantity     :integer, not null, default: 1000
#  created_at       :datetime, not null
#  updated_at       :datetime, not null
#
# Indexes:
#  market_inventory_item_type_item_id_index (item_type, item_id)
#  unique_market_item UNIQUE (market_id, item_type, item_id)
#  market_inventory_market_id_index (market_id)
#
