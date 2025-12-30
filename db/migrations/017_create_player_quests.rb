Sequel.migration do
  change do
    create_table(:player_quests) do
      primary_key :id

      foreign_key :player_id, :players, null: false, on_delete: :cascade
      foreign_key :quest_id, :quests, null: false, on_delete: :cascade

      String :status, null: false, default: "active"  # active, completed, failed
      String :progress, text: true  # JSON for quest progress tracking

      DateTime :accepted_at, null: false
      DateTime :completed_at, null: true

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :player_id
      index :quest_id
      index :status
      index [:player_id, :quest_id], unique: true, name: :unique_player_quest
    end
  end
end
