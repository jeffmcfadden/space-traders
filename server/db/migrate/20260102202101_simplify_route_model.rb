class SimplifyRouteModel < ActiveRecord::Migration[8.1]
  def up
    # Remove coast-related columns (no more coast phase)
    remove_column :routes, :coast_end_x
    remove_column :routes, :coast_end_y
    remove_column :routes, :coast_end_tick_offset

    # Remove acceleration end position columns (symmetric profile doesn't need these)
    remove_column :routes, :accel_end_x
    remove_column :routes, :accel_end_y

    # Remove fuel tracking (simplified model doesn't track fuel)
    remove_column :routes, :fuel_required

    # accel_end_tick_offset becomes the midpoint time
    # Rename it to be clearer
    rename_column :routes, :accel_end_tick_offset, :midpoint_time_offset
  end

  def down
    # Add back coast columns
    add_column :routes, :coast_end_x, :integer
    add_column :routes, :coast_end_y, :integer
    add_column :routes, :coast_end_tick_offset, :integer

    # Add back accel_end position columns
    add_column :routes, :accel_end_x, :integer
    add_column :routes, :accel_end_y, :integer

    # Add back fuel tracking
    add_column :routes, :fuel_required, :float

    # Rename midpoint back to accel_end
    rename_column :routes, :midpoint_time_offset, :accel_end_tick_offset
  end
end
