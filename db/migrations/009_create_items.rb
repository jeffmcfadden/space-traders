Sequel.migration do
  change do
    create_table(:items) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true
      String :item_type, null: false  # weapon, mining_rig, module, etc.

      Float :mass, null: false  # kg
      Float :volume, null: false  # m³

      # Type-specific attributes stored as JSON
      String :attributes, text: true  # JSON for mining_rate, damage, etc.

      BigDecimal :base_price, null: false, size: [20, 2]

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
      index :item_type
    end
  end
end
