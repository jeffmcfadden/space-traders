module SpaceTraders
  module Models
    class Armor < Sequel::Model
      include BaseMethods
      def validate
        super
        validates_presence [:name, :defense_rating, :max_health, :mass, :base_price]
        validates_unique :name
        validates_min_value 0, :defense_rating
        validates_min_value 0, :max_health
        validates_min_value 0, :mass
        validates_min_value 0, :base_price
      end
    end
  end
end

# == Schema Information
#
# Table name: armors
#
#  id             :integer, primary key, not null
#  name           :string, not null
#  description    :string
#  defense_rating :float, not null
#  max_health     :float, not null
#  mass           :float, not null
#  base_price     :decimal, not null
#  created_at     :datetime, not null
#  updated_at     :datetime, not null
#
# Indexes:
#  armors_name_index UNIQUE (name)
#  sqlite_autoindex_armors_1 UNIQUE (name)
#
