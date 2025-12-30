Sequel.migration do
  change do
    create_table(:trip_calculations) do
      primary_key :id

      foreign_key :player_ship_id, :player_ships, null: false, on_delete: :cascade
      foreign_key :destination_id, :celestial_objects, null: false

      String :status, null: false, default: "pending" # pending, calculating, completed, failed
      Float :coast_distance, default: 0.0

      String :error_message # If calculation fails

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_ship_id
      index :status
      index :created_at
    end
  end
end
