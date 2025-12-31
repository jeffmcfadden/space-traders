Sequel.migration do
  change do
    create_table(:trip_solutions) do
      primary_key :id

      foreign_key :trip_calculation_id, :trip_calculations, null: false, on_delete: :cascade, unique: true
      foreign_key :player_ship_id, :player_ships, null: false, on_delete: :cascade

      # Calculated route information
      Float :total_distance, null: false # km
      Integer :total_ticks, null: false
      Float :fuel_required, null: false # kg

      # Start and end positions (x, y coordinates in km)
      Float :start_x, null: false
      Float :start_y, null: false
      Float :end_x, null: false
      Float :end_y, null: false

      # Acceleration profile
      Float :acceleration, null: false # m/s²
      Float :max_velocity, null: false # m/s

      # Phase distances and times (in km and seconds)
      Float :acceleration_distance, null: false
      Float :acceleration_time, null: false
      Float :coast_distance, null: false
      Float :coast_time, null: false
      Float :deceleration_distance, null: false
      Float :deceleration_time, null: false

      DateTime :created_at, null: false

      index :trip_calculation_id
      index :player_ship_id
    end
  end
end
