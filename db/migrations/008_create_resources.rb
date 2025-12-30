Sequel.migration do
  change do
    create_table(:resources) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true
      String :symbol, null: false, unique: true  # Short code like "FUEL", "ORE", etc.

      Float :mass_per_unit, null: false  # kg per unit
      Float :volume_per_unit, null: false  # m³ per unit

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
      index :symbol, unique: true
    end
  end
end
