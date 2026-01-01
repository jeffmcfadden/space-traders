Sequel.migration do
  change do
    create_table(:player_ship_equipment) do
      primary_key :id

      foreign_key :player_ship_id, :player_ships, null: false, on_delete: :cascade

      String :slot_type, null: false  # engine, armor, weapon, mining_rig
      Integer :slot_number, null: false  # Which slot (1, 2, 3, etc.)

      # Polymorphic equipment reference
      String :equipment_type, null: false  # Engine, Armor, Item
      Integer :equipment_id, null: false  # ID of the engine/armor/item

      # Health for armor
      Float :current_health, null: true  # Current armor health

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_ship_id
      index [:player_ship_id, :slot_type, :slot_number], unique: true, name: :unique_ship_slot
      index [:equipment_type, :equipment_id]
    end
  end
end
