module SpaceTraders
  module Models
    class Resource < Sequel::Model
      include BaseMethods
      def validate
        super
        validates_presence [:name, :symbol, :mass_per_unit, :volume_per_unit]
        validates_unique :name
        validates_unique :symbol
        validates_min_value 0, :mass_per_unit
        validates_min_value 0, :volume_per_unit
      end

      # Calculate total mass for quantity
      def total_mass(quantity)
        mass_per_unit * quantity
      end

      # Calculate total volume for quantity
      def total_volume(quantity)
        volume_per_unit * quantity
      end
    end
  end
end

# == Schema Information
#
# Table name: resources
#
#  id              :integer, primary key, not null
#  name            :string, not null
#  description     :string
#  symbol          :string, not null
#  mass_per_unit   :float, not null
#  volume_per_unit :float, not null
#  created_at      :datetime, not null
#  updated_at      :datetime, not null
#
# Indexes:
#  resources_symbol_index UNIQUE (symbol)
#  resources_name_index UNIQUE (name)
#  sqlite_autoindex_resources_2 UNIQUE (symbol)
#  sqlite_autoindex_resources_1 UNIQUE (name)
#
