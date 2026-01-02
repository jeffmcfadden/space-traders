class RefactorGameStateToUseSeconds < ActiveRecord::Migration[8.1]
  def up
    # Add new current_time column
    add_column :game_states, :current_time, :float, default: 0.0, null: false

    # Migrate data: convert current_tick * tick_rate to current_time
    GameState.reset_column_information
    GameState.find_each do |game_state|
      time_value = game_state.current_tick * game_state.tick_rate
      game_state.update_column(:current_time, time_value)
    end

    # Remove old columns
    remove_column :game_states, :current_tick
    remove_column :game_states, :tick_rate
  end

  def down
    # Add back the old columns
    add_column :game_states, :current_tick, :integer, default: 0, null: false
    add_column :game_states, :tick_rate, :float, default: 1.0, null: false

    # Migrate data back: assume tick_rate of 1.0 and convert time to ticks
    GameState.reset_column_information
    GameState.find_each do |game_state|
      tick_value = game_state.current_time.to_i
      game_state.update_columns(current_tick: tick_value, tick_rate: 1.0)
    end

    # Remove the new column
    remove_column :game_states, :current_time
  end
end
