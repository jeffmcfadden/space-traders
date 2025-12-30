module SpaceTraders
  module Models
    class Item < Sequel::Model
      include BaseMethods
      def validate
        super
        validates_presence [:name, :item_type, :mass, :volume, :base_price]
        validates_unique :name
        validates_min_value 0, :mass
        validates_min_value 0, :volume
        validates_min_value 0, :base_price
      end

      # Parse attributes JSON
      def parsed_attributes
        attributes ? Oj.load(attributes) : {}
      rescue Oj::ParseError
        {}
      end

      # Set attributes as JSON
      def set_attributes(attrs)
        self.attributes = Oj.dump(attrs)
      end
    end
  end
end

# == Schema Information
#
# Table name: items
#
#  id          :integer, primary key, not null
#  name        :string, not null
#  description :string
#  item_type   :string, not null
#  mass        :float, not null
#  volume      :float, not null
#  attributes  :string
#  base_price  :decimal, not null
#  created_at  :datetime, not null
#  updated_at  :datetime, not null
#
# Indexes:
#  items_item_type_index (item_type)
#  items_name_index UNIQUE (name)
#  sqlite_autoindex_items_1 UNIQUE (name)
#
