Sequel.migration do
  up do
    # Convert celestial_objects position columns to integers
    alter_table(:celestial_objects) do
      set_column_type :orbital_radius, :Bignum, default: 0  # km as integer
      set_column_type :radius, :Bignum  # km as integer (physical size)
    end

    # Convert trip_calculations distance to integer
    alter_table(:trip_calculations) do
      set_column_type :coast_distance, :Bignum, default: 0  # km as integer
    end

    # Convert trip_solutions position and distance columns to integers
    alter_table(:trip_solutions) do
      set_column_type :total_distance, :Bignum  # km as integer
      set_column_type :start_x, :Bignum  # km as integer
      set_column_type :start_y, :Bignum  # km as integer
      set_column_type :end_x, :Bignum  # km as integer
      set_column_type :end_y, :Bignum  # km as integer
      set_column_type :acceleration_distance, :Bignum  # km as integer
      set_column_type :coast_distance, :Bignum  # km as integer
      set_column_type :deceleration_distance, :Bignum  # km as integer
    end
  end

  down do
    # Revert to float types
    alter_table(:celestial_objects) do
      set_column_type :orbital_radius, Float, default: 0.0
      set_column_type :radius, Float
    end

    alter_table(:trip_calculations) do
      set_column_type :coast_distance, Float, default: 0.0
    end

    alter_table(:trip_solutions) do
      set_column_type :total_distance, Float
      set_column_type :start_x, Float
      set_column_type :start_y, Float
      set_column_type :end_x, Float
      set_column_type :end_y, Float
      set_column_type :acceleration_distance, Float
      set_column_type :coast_distance, Float
      set_column_type :deceleration_distance, Float
    end
  end
end
