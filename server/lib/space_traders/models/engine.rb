module SpaceTraders
  module Models
    class Engine < Sequel::Model
      include BaseMethods
      def validate
        super
        validates_presence [:name, :thrust, :mass, :efficiency, :base_price]
        validates_unique :name
        validates_min_value 0, :thrust
        validates_min_value 0, :mass
        validates_min_value 0, :efficiency
        validates_max_value 1, :efficiency
        validates_min_value 0, :base_price
      end
    end
  end
end

# == Schema Information
#
# Table name: engines
#
#  id          :integer, primary key, not null
#  name        :string, not null
#  description :string
#  thrust      :float, not null
#  mass        :float, not null
#  efficiency  :float, not null
#  base_price  :decimal, not null
#  created_at  :datetime, not null
#  updated_at  :datetime, not null
#
# Indexes:
#  engines_name_index UNIQUE (name)
#  sqlite_autoindex_engines_1 UNIQUE (name)
#
