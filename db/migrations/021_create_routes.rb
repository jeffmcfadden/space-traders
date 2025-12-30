Sequel.migration do
  up do
    create_table(:routes) do
      primary_key :id
      foreign_key :player_ship_id, :player_ships, null: false, on_delete: :cascade

      # Coordinate points along the route (km as integers)
      Bignum :start_x, null: false
      Bignum :start_y, null: false
      Bignum :accel_end_x, null: false  # Where acceleration ends / coast begins
      Bignum :accel_end_y, null: false
      Bignum :coast_end_x, null: false  # Where coast ends / deceleration begins
      Bignum :coast_end_y, null: false
      Bignum :end_x, null: false
      Bignum :end_y, null: false

      # Timing information
      Integer :start_tick, null: false          # Absolute game tick when route starts
      Integer :accel_end_tick_offset, null: false  # Ticks from start when acceleration ends
      Integer :coast_end_tick_offset, null: false  # Ticks from start when coast ends
      Integer :end_tick_offset, null: false        # Total ticks for route (when ship arrives)

      # Physics parameters
      Float :acceleration_rate, null: false  # km/s^2
      Float :max_velocity, null: false       # km/s
      Float :fuel_required, null: false      # kg

      # Timestamps
      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_ship_id
      index :start_tick
    end
  end

  down do
    drop_table(:routes)
  end
end
