Sequel.migration do
  change do
    create_table(:players) do
      primary_key :id

      String :username, null: false, unique: true
      String :token, null: false, unique: true  # Simple auth token
      BigDecimal :credits, null: false, default: 10000.0, size: [20, 2]

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :username, unique: true
      index :token, unique: true
    end
  end
end
