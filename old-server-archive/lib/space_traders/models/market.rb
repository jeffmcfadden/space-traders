module SpaceTraders
  module Models
    class Market < Sequel::Model
      include BaseMethods
      many_to_one :celestial_object
      one_to_many :inventory, key: :market_id, class: :MarketInventory
      one_to_many :transactions

      def validate
        super
        validates_presence [:celestial_object_id, :name]
        validates_unique :celestial_object_id
      end

      # Get available items for purchase
      def available_items
        inventory_dataset.where { current_quantity > 0 }
      end

      # Check if item is available
      def has_item?(item_type, item_id)
        inventory_dataset.where(item_type: item_type, item_id: item_id).where { current_quantity > 0 }.any?
      end

      # Get price for buying
      def buy_price(item_type, item_id)
        inv = inventory_dataset.where(item_type: item_type, item_id: item_id).first
        inv&.buy_price
      end

      # Get price for selling
      def sell_price(item_type, item_id)
        inv = inventory_dataset.where(item_type: item_type, item_id: item_id).first
        inv&.sell_price
      end
    end
  end
end

# == Schema Information
#
# Table name: markets
#
#  id                  :integer, primary key, not null
#  celestial_object_id :integer, not null
#  name                :string, not null
#  description         :string
#  created_at          :datetime, not null
#  updated_at          :datetime, not null
#
# Indexes:
#  markets_celestial_object_id_index UNIQUE (celestial_object_id)
#
