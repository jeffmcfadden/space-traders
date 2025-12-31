Sequel.migration do
  change do
    create_table(:markets) do
      primary_key :id

      foreign_key :celestial_object_id, :celestial_objects, null: false, on_delete: :cascade

      String :name, null: false
      String :description, text: true

      DateTime :created_at, null: false
      DateTime :updated_at, null: false

      index :celestial_object_id, unique: true
    end
  end
end
