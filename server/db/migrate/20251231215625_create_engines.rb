class CreateEngines < ActiveRecord::Migration[8.1]
  def change
    create_table :engines do |t|
      t.string :name
      t.float :thrust
      t.float :mass
      t.float :efficiency
      t.decimal :base_price

      t.timestamps
    end
  end
end
