class CreateShips < ActiveRecord::Migration[8.1]
  def change
    create_table :ships do |t|
      t.string :name
      t.string :ship_class
      t.float :base_mass
      t.float :max_acceleration
      t.float :cargo_capacity_mass
      t.float :cargo_capacity_volume
      t.integer :engine_slots
      t.integer :armor_slots
      t.integer :weapon_slots
      t.integer :mining_rig_slots
      t.float :max_hull_health
      t.decimal :base_price

      t.timestamps
    end
  end
end
