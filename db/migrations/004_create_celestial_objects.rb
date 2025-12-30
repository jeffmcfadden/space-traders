Sequel.migration do
  change do
    create_table(:celestial_objects) do
      primary_key :id

      foreign_key :star_system_id, :star_systems, null: false, on_delete: :cascade
      foreign_key :parent_id, :celestial_objects, null: true, on_delete: :set_null  # For moons orbiting planets

      String :name, null: false
      String :type, null: false  # star, planet, moon, asteroid, station, gate
      String :description, text: true

      # Orbital parameters
      Float :orbital_radius, null: false, default: 0.0  # km
      Float :orbital_angle, null: false, default: 0.0   # radians [0, 2π]
      Float :angular_velocity, null: false, default: 0.0  # radians per tick

      # Physical properties
      Float :mass, null: true  # kg (for physics calculations)
      Float :radius, null: true  # km (physical size)

      # Mining properties (for asteroids/moons)
      TrueClass :mineable, default: false

      # Gate properties
      foreign_key :gate_destination_id, :celestial_objects, null: true  # Where this gate leads

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :star_system_id
      index :parent_id
      index :type
      index [:star_system_id, :name], unique: true
    end
  end
end
