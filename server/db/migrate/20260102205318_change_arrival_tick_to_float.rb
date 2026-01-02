class ChangeArrivalTickToFloat < ActiveRecord::Migration[8.1]
  def up
    change_column :player_ships, :arrival_tick, :float
  end

  def down
    change_column :player_ships, :arrival_tick, :integer
  end
end
