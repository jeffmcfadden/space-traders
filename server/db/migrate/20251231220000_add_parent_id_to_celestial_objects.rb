class AddParentIdToCelestialObjects < ActiveRecord::Migration[8.1]
  def change
    add_column :celestial_objects, :parent_id, :integer
    add_index :celestial_objects, :parent_id
  end
end
