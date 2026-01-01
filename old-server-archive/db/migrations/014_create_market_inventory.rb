Sequel.migration do
  change do
    create_table(:market_inventory) do
      primary_key :id

      foreign_key :market_id, :markets, null: false, on_delete: :cascade

      # Polymorphic item reference
      String :item_type, null: false  # Resource, Item, Ship, Engine, Armor
      Integer :item_id, null: false

      BigDecimal :buy_price, null: false, size: [20, 2]  # Player buys from market
      BigDecimal :sell_price, null: false, size: [20, 2]  # Player sells to market

      Integer :current_quantity, null: false, default: 0
      Integer :min_quantity, null: false, default: 0
      Integer :max_quantity, null: false, default: 1000

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :market_id
      index [:market_id, :item_type, :item_id], unique: true, name: :unique_market_item
      index [:item_type, :item_id]
    end
  end
end
