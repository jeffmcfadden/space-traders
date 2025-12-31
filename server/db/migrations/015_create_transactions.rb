Sequel.migration do
  change do
    create_table(:transactions) do
      primary_key :id

      foreign_key :player_id, :players, null: false, on_delete: :cascade
      foreign_key :market_id, :markets, null: true, on_delete: :set_null

      String :transaction_type, null: false  # buy, sell
      String :item_type, null: false  # Resource, Item, Ship, Engine, Armor
      Integer :item_id, null: false
      Integer :quantity, null: false
      BigDecimal :unit_price, null: false, size: [20, 2]
      BigDecimal :total_amount, null: false, size: [20, 2]

      String :details, text: true  # JSON for additional info

      DateTime :created_at, null: false

      index :player_id
      index :market_id
      index :transaction_type
      index :created_at
    end
  end
end
