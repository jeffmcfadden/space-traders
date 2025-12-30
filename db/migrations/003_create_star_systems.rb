Sequel.migration do
  change do
    create_table(:star_systems) do
      primary_key :id

      String :name, null: false, unique: true
      String :description, text: true

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :name, unique: true
    end
  end
end
