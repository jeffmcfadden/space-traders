Sequel.migration do
  change do
    create_table(:ships) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true
      String :ship_class, null: false  # starter, freighter, fighter, miner, etc.

      # Physical properties
      Float :base_mass, null: false  # kg (empty ship mass)
      Float :max_acceleration, null: false  # m/s² (structural limit)

      # Cargo capacity
      Float :cargo_capacity_mass, null: false  # kg
      Float :cargo_capacity_volume, null: false  # m³

      # Equipment slots
      Integer :engine_slots, null: false, default: 1
      Integer :armor_slots, null: false, default: 1
      Integer :weapon_slots, null: false, default: 0
      Integer :mining_rig_slots, null: false, default: 0

      # Hull
      Float :max_hull_health, null: false, default: 100.0

      # Base price (for purchasing)
      BigDecimal :base_price, null: false, size: [20, 2]

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
      index :ship_class
    end
  end
end
