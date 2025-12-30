module SpaceTraders
  module Models
    class Ship < Sequel::Model
      include BaseMethods
      one_to_many :player_ships

      def validate
        super
        validates_presence [:name, :ship_class, :base_mass, :max_acceleration,
                           :cargo_capacity_mass, :cargo_capacity_volume,
                           :max_hull_health, :base_price]
        validates_unique :name
        validates_min_value 0, :base_mass
        validates_min_value 0, :max_acceleration
        validates_min_value 0, :cargo_capacity_mass
        validates_min_value 0, :cargo_capacity_volume
        validates_min_value 0, :engine_slots
        validates_min_value 0, :armor_slots
        validates_min_value 0, :weapon_slots
        validates_min_value 0, :mining_rig_slots
        validates_min_value 0, :max_hull_health
        validates_min_value 0, :base_price
      end
    end
  end
end

# == Schema Information
#
# Table name: ships
#
#  id                    :integer, primary key, not null
#  name                  :string, not null
#  description           :string
#  ship_class            :string, not null
#  base_mass             :float, not null
#  max_acceleration      :float, not null
#  cargo_capacity_mass   :float, not null
#  cargo_capacity_volume :float, not null
#  engine_slots          :integer, not null, default: 1
#  armor_slots           :integer, not null, default: 1
#  weapon_slots          :integer, not null, default: 0
#  mining_rig_slots      :integer, not null, default: 0
#  max_hull_health       :float, not null, default: 100.0
#  base_price            :decimal, not null
#  created_at            :datetime, not null
#  updated_at            :datetime, not null
#
# Indexes:
#  ships_ship_class_index (ship_class)
#  ships_name_index UNIQUE (name)
#  sqlite_autoindex_ships_1 UNIQUE (name)
#
