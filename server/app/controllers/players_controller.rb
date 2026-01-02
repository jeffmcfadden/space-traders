class PlayersController < ApplicationController
  # GET /players/me
  def me
    unless Current.player
      render json: { error: "No player set. Create a player first." }, status: :unauthorized
      return
    end

    player = Current.player
    ship = player.main_ship

    if ship
      # Get current game time
      game_state = GameState.instance
      current_time = game_state.current_time

      # Get position - if traveling, use route position; otherwise use location
      if ship.traveling?
        position_obj = CelestialNavigator.current_position(ship, current_time)
        position = position_obj ? position_obj.point.to_h : { x: 0, y: 0 }
        location_name = "In transit"
        location_data = {
          id: ship.current_location.id,
          name: location_name,
          type: ship.current_location.celestial_type,
          star_system: ship.current_location.star_system.name
        }
      else
        location = ship.current_location
        position = location.absolute_position.point.to_h
        location_name = location.name
        location_data = {
          id: location.id,
          name: location_name,
          type: location.celestial_type,
          star_system: location.star_system.name
        }
      end

      # Get ship equipment
      engines = ship.engines
      total_thrust = ship.total_thrust

      ship_data = {
        id: ship.id,
        name: ship.name,
        state: ship.state,
        hull_health: ship.hull_health,
        fuel: ship.fuel,
        location: location_data,
        position: position,
        equipment: {
          engines: engines.map { |e| { id: e.id, name: e.name, thrust: e.thrust } },
          total_thrust: total_thrust
        },
        cargo: {
          mass: 0.0,  # TODO: ship.cargo_mass when PlayerShipCargo model exists
          volume: 0.0,  # TODO: ship.cargo_volume when PlayerShipCargo model exists
          capacity_mass: ship.ship.cargo_capacity_mass,
          capacity_volume: ship.ship.cargo_capacity_volume
        },
        total_mass: ship.total_mass
      }

      # Add destination info if traveling
      if ship.traveling? && ship.destination
        destination = ship.destination
        ship_data[:destination] = {
          id: destination.id,
          name: destination.name,
          type: destination.celestial_type,
          arrival_time: ship.arrival_time
        }

        # Get travel progress from CelestialNavigator
        progress = CelestialNavigator.travel_progress(ship, current_time)
        if progress
          ship_data[:travel] = {
            current_time: progress[:current_time],
            end_time: progress[:end_time],
            time_remaining: progress[:remaining_time],
            progress_percent: progress[:progress_percent],
            phase: progress[:phase],
            velocity_km_s: progress[:velocity]
          }
        end
      end
    else
      ship_data = nil
    end

    render json: {
      player: {
        id: player.id,
        username: player.username,
        credits: player.credits
      },
      ship: ship_data,
      game_state: {
        current_tick: GameState.instance.current_tick,
        tick_rate: GameState.instance.tick_rate,
        status: GameState.instance.status
      }
    }
  end

  # POST /player/:id/reset
  def reset
    player = Player.find(params[:id])

    # Remove all existing player ships and related data
    player.player_ships.each do |ship|
      ship.routes.destroy_all
      ship.equipment.destroy_all
      # ship.cargo.destroy_all  # Uncomment when PlayerShipCargo model exists
    end
    player.player_ships.destroy_all

    # Ensure we have a star system and celestial objects
    star_system = ensure_star_system
    earth = ensure_earth(star_system)

    # Ensure we have a ship template and engine
    ship_template = ensure_ship_template
    engine = ensure_engine

    # Create new player ship
    player_ship = PlayerShip.create!(
      player: player,
      ship: ship_template,
      current_location: earth,
      name: "#{player.name}'s Ship",
      state: "orbiting",
      hull_health: ship_template.max_hull_health,
      fuel: 1000.0,
      orbital_angle: 0.0
    )

    # Add engine as equipment
    PlayerShipEquipment.create!(
      player_ship: player_ship,
      equipment_id: engine.id,
      equipment_type: "Engine",
      slot_type: "engine"
    )

    render json: {
      status: "success",
      player: {
        id: player.id,
        name: player.name
      },
      ship: {
        id: player_ship.id,
        name: player_ship.name,
        state: player_ship.state,
        location: earth.name,
        hull_health: player_ship.hull_health,
        fuel: player_ship.fuel
      }
    }
  end

  private

  def ensure_star_system
    StarSystem.find_by(name: "Sol") || raise("Universe not initialized! Run: Universe.reset!")
  end

  def ensure_earth(star_system)
    CelestialObject.find_by(
      star_system: star_system,
      name: "Earth",
      celestial_type: "planet"
    ) || raise("Earth not found! Run: Universe.reset!")
  end

  def ensure_ship_template
    Ship.find_or_create_by!(name: "Starter Ship") do |ship|
      ship.ship_class = "light_freighter"
      ship.base_mass = 10_000.0  # 10 metric tons
      ship.max_hull_health = 100.0
      ship.max_acceleration = 10.0  # m/s²
      ship.cargo_capacity_mass = 5_000.0  # 5 metric tons
      ship.cargo_capacity_volume = 50.0  # 50 cubic meters
      ship.engine_slots = 1
      ship.weapon_slots = 0
      ship.armor_slots = 0
      ship.mining_rig_slots = 0
      ship.base_price = 50_000
    end
  end

  def ensure_engine
    Engine.find_or_create_by!(name: "Basic Ion Drive") do |engine|
      engine.thrust = 100_000.0  # 100 kN
      engine.mass = 1_000.0  # 1 metric ton
      engine.efficiency = 0.8
      engine.base_price = 10_000
    end
  end
end
