Sequel.migration do
  change do
    create_table(:armors) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true

      Float :defense_rating, null: false  # Damage reduction factor
      Float :max_health, null: false  # Armor hit points
      Float :mass, null: false  # kg

      BigDecimal :base_price, null: false, size: [20, 2]

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
    end
  end
end
