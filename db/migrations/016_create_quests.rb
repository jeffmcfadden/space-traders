Sequel.migration do
  change do
    create_table(:quests) do
      primary_key :id

      String :name, null: false
      String :description, text: true
      String :quest_type, null: false  # delivery, mining, exploration

      String :requirements, text: true  # JSON for quest objectives
      BigDecimal :credit_reward, null: false, size: [20, 2]
      String :item_rewards, text: true  # JSON for item rewards

      TrueClass :repeatable, default: false

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :quest_type
    end
  end
end
