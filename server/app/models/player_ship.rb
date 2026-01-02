class PlayerShip < ApplicationRecord
  VALID_STATES = %w[orbiting traveling mining docked jumping].freeze

  belongs_to :player
  belongs_to :ship
  belongs_to :current_location, class_name: 'CelestialObject', optional: true
  belongs_to :destination, class_name: 'CelestialObject', optional: true
  has_many :equipment, class_name: 'PlayerShipEquipment', foreign_key: :player_ship_id
  has_many :cargo, class_name: 'PlayerShipCargo', foreign_key: :player_ship_id
  has_many :routes, foreign_key: :player_ship_id

  validates :player_id, :ship_id, :current_location_id, :name, :state, :hull_health, presence: true
  validates :state, inclusion: { in: VALID_STATES }
  validates :hull_health, numericality: { greater_than_or_equal_to: 0 }
  validates :fuel, numericality: { greater_than_or_equal_to: 0 }
  validate :validate_travel_state
  validate :validate_hull_health_max

  # Time-based aliases for tick columns (database stores time values in seconds)
  def arrival_time
    arrival_tick
  end

  def arrival_time=(value)
    self.arrival_tick = value
  end

  def validate_travel_state
    if state == "traveling"
      errors.add(:destination_id, "must be present when traveling") if destination_id.blank?
      errors.add(:arrival_time, "must be present when traveling") if arrival_time.blank?
    end
  end

  def validate_hull_health_max
    if ship && hull_health > ship.max_hull_health
      errors.add(:hull_health, "cannot exceed max hull health")
    end
  end

  # State checks
  def orbiting?
    state == "orbiting"
  end

  def traveling?
    state == "traveling"
  end

  def mining?
    state == "mining"
  end

  def docked?
    state == "docked"
  end

  def jumping?
    state == "jumping"
  end

  # Calculate total cargo mass
  def cargo_mass
    return 0.0 unless defined?(PlayerShipCargo)

    cargo.sum(0.0) do |c|
      if c.cargo_type == "Resource"
        resource = Resource.find_by(id: c.cargo_id)
        resource ? resource.mass_per_unit * c.quantity : 0
      else
        item = Item.find_by(id: c.cargo_id)
        item ? item.mass * c.quantity : 0
      end
    end
  rescue NameError
    0.0
  end

  # Calculate total cargo volume
  def cargo_volume
    return 0.0 unless defined?(PlayerShipCargo)

    cargo.sum(0.0) do |c|
      if c.cargo_type == "Resource"
        resource = Resource.find_by(id: c.cargo_id)
        resource ? resource.volume_per_unit * c.quantity : 0
      else
        item = Item.find_by(id: c.cargo_id)
        item ? item.volume * c.quantity : 0
      end
    end
  rescue NameError
    0.0
  end

  # Check if cargo has space
  def has_cargo_space?(mass, volume)
    (cargo_mass + mass) <= ship.cargo_capacity_mass &&
      (cargo_volume + volume) <= ship.cargo_capacity_volume
  end

  # Calculate total ship mass (for physics)
  def total_mass
    base = ship.base_mass
    engines_mass = equipment.where(slot_type: "engine").sum(0.0) do |eq|
      Engine.find_by(id: eq.equipment_id)&.mass || 0
    end
    armor_mass = equipment.where(slot_type: "armor").sum(0.0) do |eq|
      Armor.find_by(id: eq.equipment_id)&.mass || 0
    end
    base + engines_mass + armor_mass + cargo_mass + fuel
  end

  # Get installed engines
  def engines
    equipment.where(slot_type: "engine").map do |eq|
      Engine.find_by(id: eq.equipment_id)
    end.compact
  end

  # Get installed armor
  def armors
    equipment.where(slot_type: "armor").map do |eq|
      Armor.find_by(id: eq.equipment_id)
    end.compact
  end

  # Calculate total thrust
  def total_thrust
    engines.sum(&:thrust)
  end


  # Get the ship's current position
  # @param time [Numeric, nil] Current game time in seconds (required for traveling ships)
  # @return [Position] the player ship's position
  def position(time = nil)
    case state
    when "orbiting"
      current_location.absolute_position
    when "traveling"
      raise ArgumentError, "time parameter required for traveling ships" unless time
      CelestialNavigator.current_position(self, time) || current_location&.absolute_position
    else
      # For other states (mining, docked, jumping), use current location
      current_location&.absolute_position
    end
  end

  # Get the ship's current velocity
  # @return [Float, nil] Velocity in m/s if traveling, nil otherwise
  def velocity
    return nil unless traveling?

    game_state = GameState.instance
    current_time = game_state.current_time

    # Get the active route
    route = routes.order(start_time: :desc).first
    return nil unless route

    # Get velocity in km/s and convert to m/s
    velocity_km_s = route.velocity_at_time(current_time)
    velocity_km_s * 1000.0
  end

  # Instantly teleport ship to a destination (for debugging)
  # @param celestial_object [CelestialObject] Destination to warp to
  # @return [Boolean] true if successful
  def warp_to(celestial_object)
    raise ArgumentError, "celestial_object must be a CelestialObject" unless celestial_object.is_a?(CelestialObject)

    # Clear any existing routes
    routes.destroy_all

    # Update ship state and location
    update!(
      current_location: celestial_object,
      state: "orbiting",
      destination_id: nil,
      arrival_time: nil,
      orbital_angle: rand * 2 * Math::PI  # Random position in orbit
    )
  end

  # Initiate travel to a destination
  # @param destination [CelestialObject] Destination to travel to
  # @param acceleration [Float] Acceleration rate in m/s² (default: 10)
  # @return [Hash] Result with route info, or error
  def travel_to(destination:, acceleration: 10)
    # Validate ship state
    unless orbiting?
      return { error: "Ship is already #{state}", success: false }
    end

    # Can't travel to current location
    if current_location == destination
      return { error: "Already at #{destination.name}", success: false }
    end

    # Get current game time
    game_state = GameState.instance
    current_time = game_state.current_time

    # Calculate route using simplified physics engine
    begin
      result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
        player_ship: self,
        destination: destination,
        current_time: current_time,
        acceleration: acceleration
      )
    rescue => e
      return { error: "Route calculation failed: #{e.message}", success: false }
    end

    # Check if calculation converged
    unless result.converged
      return {
        error: "Route calculation did not converge after #{result.iterations} iterations",
        success: false
      }
    end

    # Get travel plan and positions
    travel_plan = result.travel_plan
    start_position_obj = result.start_position
    end_position_obj = result.end_position
    total_time = result.total_time
    arrival_time = current_time + total_time

    # Convert Position objects to Cartesian coordinates for storage
    start_point = start_position_obj.point
    end_point = end_position_obj.point

    # Create route record
    route = routes.create!(
      start_x: start_point.x.round,
      start_y: start_point.y.round,
      end_x: end_point.x.round,
      end_y: end_point.y.round,
      start_time: current_time,
      midpoint_time_offset: travel_plan.acceleration_time,
      end_time_offset: total_time,
      acceleration_rate: acceleration,
      max_velocity: travel_plan.max_velocity
    )

    # Update ship state (no fuel deduction in simplified model)
    update!(
      state: "traveling",
      destination: destination,
      arrival_time: arrival_time
    )

    {
      success: true,
      route: route,
      destination: destination,
      start_time: current_time,
      arrival_time: arrival_time,
      total_time: total_time,
      iterations: result.iterations,
      travel_plan: travel_plan
    }
  end
end

# == Schema Information
#
# Table name: player_ships
#
#  id                  :integer          not null, primary key
#  arrival_tick        :float
#  fuel                :float
#  hull_health         :float
#  name                :string
#  orbital_angle       :float
#  state               :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  current_location_id :integer
#  destination_id      :integer
#  player_id           :integer          not null
#  ship_id             :integer          not null
#
# Indexes
#
#  index_player_ships_on_player_id  (player_id)
#  index_player_ships_on_ship_id    (ship_id)
#
# Foreign Keys
#
#  player_id  (player_id => players.id)
#  ship_id    (ship_id => ships.id)
#
