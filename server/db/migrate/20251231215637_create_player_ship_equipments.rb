class CreatePlayerShipEquipments < ActiveRecord::Migration[8.1]
  def change
    create_table :player_ship_equipments do |t|
      t.references :player_ship, null: false, foreign_key: true
      t.string :slot_type
      t.integer :slot_number
      t.string :equipment_type
      t.integer :equipment_id

      t.timestamps
    end
  end
end
