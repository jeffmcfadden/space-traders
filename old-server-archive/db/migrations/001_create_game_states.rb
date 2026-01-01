Sequel.migration do
  change do
    create_table(:game_states) do
      primary_key :id

      Integer :current_tick, null: false, default: 0
      Float :tick_rate, null: false, default: 1.0  # seconds per tick
      DateTime :started_at
      DateTime :paused_at
      String :status, null: false, default: "stopped"  # stopped, running, paused

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :status
    end
  end
end
