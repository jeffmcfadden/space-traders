class CreatePlayerShips < ActiveRecord::Migration[8.1]
  def change
    create_table :player_ships do |t|
      t.references :player, null: false, foreign_key: true
      t.references :ship, null: false, foreign_key: true
      t.integer :current_location_id
      t.string :name
      t.string :state
      t.integer :destination_id
      t.integer :arrival_tick
      t.float :orbital_angle
      t.float :hull_health
      t.float :fuel

      t.timestamps
    end
  end
end
