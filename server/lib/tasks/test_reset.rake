namespace :test do
  desc "Test the player reset endpoint"
  task reset: :environment do
    # Create a test player
    player = Player.find_or_create_by!(username: "test_player") do |p|
      p.credits = 1000
    end

    puts "Testing player reset for: #{player.username} (ID: #{player.id})"

    # Delete any existing ships
    player.player_ships.destroy_all

    # Create test data
    star_system = StarSystem.find_or_create_by!(name: "Sol") do |ss|
      ss.description = "The Solar System"
    end

    sun = CelestialObject.find_or_create_by!(
      star_system: star_system,
      name: "Sun",
      celestial_type: "star"
    ) do |obj|
      obj.parent = nil
      obj.orbital_radius = 0
      obj.orbital_angle = 0
      obj.angular_velocity = 0
    end

    earth = CelestialObject.find_or_create_by!(
      star_system: star_system,
      name: "Earth",
      celestial_type: "planet"
    ) do |obj|
      obj.parent = sun
      obj.orbital_radius = 149_600_000
      obj.orbital_angle = 0
      obj.angular_velocity = 2 * Math::PI / (365.25 * 24 * 60 * 60)
    end

    ship_template = Ship.find_or_create_by!(name: "Starter Ship") do |ship|
      ship.ship_class = "light_freighter"
      ship.base_mass = 10_000.0
      ship.max_hull_health = 100.0
      ship.max_acceleration = 10.0
      ship.cargo_capacity_mass = 5_000.0
      ship.cargo_capacity_volume = 50.0
      ship.engine_slots = 1
      ship.weapon_slots = 0
      ship.armor_slots = 0
      ship.mining_rig_slots = 0
      ship.base_price = 50_000
    end

    engine = Engine.find_or_create_by!(name: "Basic Ion Drive") do |e|
      e.thrust = 100_000.0
      e.mass = 1_000.0
      e.efficiency = 0.8
      e.base_price = 10_000
    end

    # Create player ship
    player_ship = PlayerShip.create!(
      player: player,
      ship: ship_template,
      current_location: earth,
      name: "#{player.username}'s Ship",
      state: "orbiting",
      hull_health: ship_template.max_hull_health,
      fuel: 1000.0,
      orbital_angle: 0.0
    )

    # Add engine
    PlayerShipEquipment.create!(
      player_ship: player_ship,
      equipment_id: engine.id,
      slot_type: "engine"
    )

    puts "\n✓ Reset successful!"
    puts "\nPlayer Ship Details:"
    puts "  Name: #{player_ship.name}"
    puts "  State: #{player_ship.state}"
    puts "  Location: #{player_ship.current_location.name}"
    puts "  Hull Health: #{player_ship.hull_health}"
    puts "  Fuel: #{player_ship.fuel}"
    puts "  Equipment: #{player_ship.equipment.count} items"

    if player_ship.equipment.any?
      eq = player_ship.equipment.first
      eng = Engine.find(eq.equipment_id)
      puts "  Engine: #{eng.name} (#{eng.thrust}N thrust)"
    end

    puts "\nTest complete!"
  end
end
