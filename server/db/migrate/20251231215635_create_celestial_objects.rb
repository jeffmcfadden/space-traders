class CreateCelestialObjects < ActiveRecord::Migration[8.1]
  def change
    create_table :celestial_objects do |t|
      t.references :star_system, null: false, foreign_key: true
      t.string :name
      t.string :celestial_type
      t.string :description
      t.integer :orbital_radius
      t.float :orbital_angle
      t.float :angular_velocity
      t.float :mass
      t.integer :radius
      t.boolean :mineable

      t.timestamps
    end
  end
end
