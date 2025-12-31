Sequel.migration do
  change do
    create_table(:player_ships) do
      primary_key :id

      foreign_key :player_id, :players, null: false, on_delete: :cascade
      foreign_key :ship_id, :ships, null: false  # Ship class template
      foreign_key :current_location_id, :celestial_objects, null: false

      String :name, null: false  # Custom name given by player
      String :state, null: false, default: "orbiting"  # orbiting, traveling, mining, docked, jumping

      # Travel state
      foreign_key :destination_id, :celestial_objects, null: true
      Integer :arrival_tick, null: true

      # Position (when orbiting)
      Float :orbital_angle, null: true  # radians [0, 2π]

      # Health
      Float :hull_health, null: false

      # Fuel (stored as resource in cargo, but tracked here for convenience)
      Float :fuel, null: false, default: 0.0

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_id
      index :ship_id
      index :current_location_id
      index :state
      index :arrival_tick
    end
  end
end
