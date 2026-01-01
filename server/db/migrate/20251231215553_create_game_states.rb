class CreateGameStates < ActiveRecord::Migration[8.1]
  def change
    create_table :game_states do |t|
      t.integer :current_tick, null: false, default: 0
      t.float :tick_rate, null: false, default: 1.0
      t.datetime :started_at
      t.datetime :paused_at
      t.string :status, null: false, default: 'stopped'

      t.timestamps
    end

    add_index :game_states, :status
  end
end
