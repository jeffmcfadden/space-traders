module SpaceTraders
  module Models
    class StarSystem < Sequel::Model
      include BaseMethods
      one_to_many :celestial_objects

      def validate
        super
        validates_presence [:name]
        validates_unique :name
      end
    end
  end
end

# == Schema Information
#
# Table name: star_systems
#
#  id          :integer, primary key, not null
#  name        :string, not null
#  description :string
#  created_at  :datetime, not null
#  updated_at  :datetime, not null
#
# Indexes:
#  star_systems_name_index UNIQUE (name)
#  sqlite_autoindex_star_systems_1 UNIQUE (name)
#
