ENV["RACK_ENV"] = "test"

require "tldr"
require_relative "../lib/space_traders"

# Base class for all tests
class TLDR
  def setup
    # Reset database state before each test
    SpaceTraders::Database.connection.tables.each do |table|
      SpaceTraders::Database.connection[table].delete
    end
  end

  # Helper method to get database connection
  def db
    SpaceTraders::Database.connection
  end
end
