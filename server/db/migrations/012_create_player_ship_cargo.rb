Sequel.migration do
  change do
    create_table(:player_ship_cargo) do
      primary_key :id

      foreign_key :player_ship_id, :player_ships, null: false, on_delete: :cascade

      # Polymorphic cargo reference
      String :cargo_type, null: false  # Resource or Item
      Integer :cargo_id, null: false  # ID of the resource or item

      Integer :quantity, null: false, default: 1

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_ship_id
      index [:player_ship_id, :cargo_type, :cargo_id], unique: true, name: :unique_ship_cargo
      index [:cargo_type, :cargo_id]
    end
  end
end
