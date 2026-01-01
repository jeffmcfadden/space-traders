# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_31_220000) do
  create_table "celestial_objects", force: :cascade do |t|
    t.float "angular_velocity"
    t.string "celestial_type"
    t.datetime "created_at", null: false
    t.string "description"
    t.float "mass"
    t.boolean "mineable"
    t.string "name"
    t.float "orbital_angle"
    t.integer "orbital_radius"
    t.integer "parent_id"
    t.integer "radius"
    t.integer "star_system_id", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_celestial_objects_on_parent_id"
    t.index ["star_system_id"], name: "index_celestial_objects_on_star_system_id"
  end

  create_table "engines", force: :cascade do |t|
    t.decimal "base_price"
    t.datetime "created_at", null: false
    t.float "efficiency"
    t.float "mass"
    t.string "name"
    t.float "thrust"
    t.datetime "updated_at", null: false
  end

  create_table "game_states", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "current_tick", default: 0, null: false
    t.datetime "paused_at"
    t.datetime "started_at"
    t.string "status", default: "stopped", null: false
    t.float "tick_rate", default: 1.0, null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_game_states_on_status"
  end

  create_table "player_ship_equipments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "equipment_id"
    t.string "equipment_type"
    t.integer "player_ship_id", null: false
    t.integer "slot_number"
    t.string "slot_type"
    t.datetime "updated_at", null: false
    t.index ["player_ship_id"], name: "index_player_ship_equipments_on_player_ship_id"
  end

  create_table "player_ships", force: :cascade do |t|
    t.integer "arrival_tick"
    t.datetime "created_at", null: false
    t.integer "current_location_id"
    t.integer "destination_id"
    t.float "fuel"
    t.float "hull_health"
    t.string "name"
    t.float "orbital_angle"
    t.integer "player_id", null: false
    t.integer "ship_id", null: false
    t.string "state"
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_player_ships_on_player_id"
    t.index ["ship_id"], name: "index_player_ships_on_ship_id"
  end

  create_table "players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "credits"
    t.datetime "updated_at", null: false
    t.string "username"
  end

  create_table "routes", force: :cascade do |t|
    t.integer "accel_end_tick_offset"
    t.integer "accel_end_x"
    t.integer "accel_end_y"
    t.float "acceleration_rate"
    t.integer "coast_end_tick_offset"
    t.integer "coast_end_x"
    t.integer "coast_end_y"
    t.datetime "created_at", null: false
    t.integer "end_tick_offset"
    t.integer "end_x"
    t.integer "end_y"
    t.float "fuel_required"
    t.float "max_velocity"
    t.integer "player_ship_id", null: false
    t.integer "start_tick"
    t.integer "start_x"
    t.integer "start_y"
    t.datetime "updated_at", null: false
    t.index ["player_ship_id"], name: "index_routes_on_player_ship_id"
  end

  create_table "ships", force: :cascade do |t|
    t.integer "armor_slots"
    t.float "base_mass"
    t.decimal "base_price"
    t.float "cargo_capacity_mass"
    t.float "cargo_capacity_volume"
    t.datetime "created_at", null: false
    t.integer "engine_slots"
    t.float "max_acceleration"
    t.float "max_hull_health"
    t.integer "mining_rig_slots"
    t.string "name"
    t.string "ship_class"
    t.datetime "updated_at", null: false
    t.integer "weapon_slots"
  end

  create_table "star_systems", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "celestial_objects", "star_systems"
  add_foreign_key "player_ship_equipments", "player_ships"
  add_foreign_key "player_ships", "players"
  add_foreign_key "player_ships", "ships"
  add_foreign_key "routes", "player_ships"
end
