Sequel.migration do
  change do
    create_table(:engines) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true

      Float :thrust, null: false  # Newtons
      Float :mass, null: false  # kg
      Float :efficiency, null: false  # Energy conversion efficiency (0.0-1.0)

      BigDecimal :base_price, null: false, size: [20, 2]

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
    end
  end
end
