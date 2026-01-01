class CreateRoutes < ActiveRecord::Migration[8.1]
  def change
    create_table :routes do |t|
      t.references :player_ship, null: false, foreign_key: true
      t.integer :start_x
      t.integer :start_y
      t.integer :accel_end_x
      t.integer :accel_end_y
      t.integer :coast_end_x
      t.integer :coast_end_y
      t.integer :end_x
      t.integer :end_y
      t.integer :start_tick
      t.integer :accel_end_tick_offset
      t.integer :coast_end_tick_offset
      t.integer :end_tick_offset
      t.float :acceleration_rate
      t.float :max_velocity
      t.float :fuel_required

      t.timestamps
    end
  end
end
