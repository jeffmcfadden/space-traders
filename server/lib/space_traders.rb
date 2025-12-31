require "sequel"
require "oj"
require "logger"

# Main module for Space Traders MMORPG
module SpaceTraders
  class << self
    attr_accessor :env, :root

    def initialize!
      @env = ENV["RACK_ENV"] || "development"
      @root = File.expand_path("..", __dir__)
    end
  end
end

# Initialize
SpaceTraders.initialize!

# Load database configuration
require_relative "../config/database"

# Connect to database
SpaceTraders::Database.connect!(SpaceTraders.env)

# Load models
require_relative "space_traders/models/base"
require_relative "space_traders/models/game_state"
require_relative "space_traders/models/player"
require_relative "space_traders/models/star_system"
require_relative "space_traders/models/celestial_object"
require_relative "space_traders/models/ship"
require_relative "space_traders/models/engine"
require_relative "space_traders/models/armor"
require_relative "space_traders/models/resource"
require_relative "space_traders/models/item"
require_relative "space_traders/models/player_ship"
require_relative "space_traders/models/player_ship_equipment"
require_relative "space_traders/models/player_ship_cargo"
require_relative "space_traders/models/market"
require_relative "space_traders/models/market_inventory"
require_relative "space_traders/models/transaction"
require_relative "space_traders/models/quest"
require_relative "space_traders/models/player_quest"
require_relative "space_traders/models/trip_calculation"
require_relative "space_traders/models/trip_solution"
require_relative "space_traders/models/route"

# Load physics modules
require_relative "space_traders/physics/constants"
require_relative "space_traders/physics/orbital_calculator"
require_relative "space_traders/physics/fuel_calculator"
require_relative "space_traders/physics/travel_calculator"
require_relative "space_traders/physics/trajectory_planner"
require_relative "space_traders/physics/damage_calculator"

# Load simulation modules
# (Will be added in Phase 3)

# Load services
# (Will be added in Phases 5-8)

# Load validators
# (Will be added in Phase 4)

# Load API
# (Will be added in Phase 4)
