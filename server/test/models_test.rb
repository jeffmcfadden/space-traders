class ModelsTest < TLDR
  # GameState tests
  def test_game_state_singleton
    gs1 = SpaceTraders::Models::GameState.instance
    gs2 = SpaceTraders::Models::GameState.instance
    assert_equal gs1.id, gs2.id
  end

  def test_game_state_validations
    gs = SpaceTraders::Models::GameState.create(
      current_tick: 0,
      tick_rate: 1.0,
      status: "running"
    )
    assert gs.valid?
  end

  def test_game_state_tick
    gs = SpaceTraders::Models::GameState.instance
    initial_tick = gs.current_tick
    gs.tick!
    assert_equal initial_tick + 1, gs.reload.current_tick
  end

  # Player tests
  def test_player_creation
    player = SpaceTraders::Models::Player.create(
      username: "test_user",
      credits: 1000.0
    )
    assert player.valid?
    assert player.token
    assert_equal "test_user", player.username
    assert_equal 1000.0, player.credits
  end

  def test_player_unique_username
    SpaceTraders::Models::Player.create(username: "alice", credits: 100)
    player2 = SpaceTraders::Models::Player.new(username: "alice", credits: 200)
    assert !player2.valid?
  end

  def test_player_credits_management
    player = SpaceTraders::Models::Player.create(username: "bob", credits: 1000)
    player.add_credits(500)
    assert_equal 1500, player.reload.credits

    player.deduct_credits(300)
    assert_equal 1200, player.reload.credits
  end

  # StarSystem tests
  def test_star_system_creation
    system = SpaceTraders::Models::StarSystem.create(
      name: "Solar System",
      description: "Our home system"
    )
    assert system.valid?
    assert_equal "Solar System", system.name
  end

  # CelestialObject tests
  def test_celestial_object_creation
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    star = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Sun",
      type: "star",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    assert star.valid?
    assert star.star?
  end

  def test_celestial_object_types
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 149597870.7,
      orbital_angle: 0,
      angular_velocity: 0.00001
    )
    assert planet.planet?
    assert !planet.star?
  end

  # Ship tests
  def test_ship_creation
    ship = SpaceTraders::Models::Ship.create(
      name: "Starter",
      ship_class: "starter",
      base_mass: 1000,
      max_acceleration: 10,
      cargo_capacity_mass: 500,
      cargo_capacity_volume: 100,
      max_hull_health: 100,
      base_price: 5000
    )
    assert ship.valid?
  end

  # Engine tests
  def test_engine_creation
    engine = SpaceTraders::Models::Engine.create(
      name: "Basic Engine",
      thrust: 10000,
      mass: 100,
      efficiency: 0.8,
      base_price: 1000
    )
    assert engine.valid?
    assert_equal 10000, engine.thrust
  end

  # Armor tests
  def test_armor_creation
    armor = SpaceTraders::Models::Armor.create(
      name: "Steel Plating",
      defense_rating: 10,
      max_health: 100,
      mass: 50,
      base_price: 500
    )
    assert armor.valid?
  end

  # Resource tests
  def test_resource_creation
    fuel = SpaceTraders::Models::Resource.create(
      name: "Fuel",
      symbol: "FUEL",
      mass_per_unit: 1.0,
      volume_per_unit: 0.1
    )
    assert fuel.valid?
    assert_equal "FUEL", fuel.symbol
  end

  def test_resource_calculations
    ore = SpaceTraders::Models::Resource.create(
      name: "Iron Ore",
      symbol: "ORE",
      mass_per_unit: 2.0,
      volume_per_unit: 0.5
    )
    assert_equal 20.0, ore.total_mass(10)
    assert_equal 5.0, ore.total_volume(10)
  end

  # Item tests
  def test_item_creation
    item = SpaceTraders::Models::Item.create(
      name: "Mining Laser",
      item_type: "mining_rig",
      mass: 50,
      volume: 10,
      attributes: '{"mining_rate": 10}',
      base_price: 2000
    )
    assert item.valid?
    assert_equal "mining_rig", item.item_type
  end

  # PlayerShip tests
  def test_player_ship_creation
    player = SpaceTraders::Models::Player.create(username: "pilot", credits: 1000)
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    location = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    ship = SpaceTraders::Models::Ship.create(
      name: "Starter",
      ship_class: "starter",
      base_mass: 1000,
      max_acceleration: 10,
      cargo_capacity_mass: 500,
      cargo_capacity_volume: 100,
      max_hull_health: 100,
      base_price: 5000
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship.id,
      current_location_id: location.id,
      name: "My Ship",
      state: "orbiting",
      hull_health: 100,
      fuel: 100
    )
    assert player_ship.valid?
    assert player_ship.orbiting?
  end

  # Market tests
  def test_market_creation
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    station = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Trade Station",
      type: "station",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    market = SpaceTraders::Models::Market.create(
      celestial_object_id: station.id,
      name: "Central Market"
    )
    assert market.valid?
  end

  # MarketInventory tests
  def test_market_inventory
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    station = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Station",
      type: "station",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    market = SpaceTraders::Models::Market.create(
      celestial_object_id: station.id,
      name: "Market"
    )
    fuel = SpaceTraders::Models::Resource.create(
      name: "Fuel",
      symbol: "FUEL",
      mass_per_unit: 1.0,
      volume_per_unit: 0.1
    )
    inventory = SpaceTraders::Models::MarketInventory.create(
      market_id: market.id,
      item_type: "Resource",
      item_id: fuel.id,
      buy_price: 10.0,
      sell_price: 8.0,
      current_quantity: 1000
    )
    assert inventory.valid?
    assert inventory.in_stock?
  end

  # Quest tests
  def test_quest_creation
    quest = SpaceTraders::Models::Quest.create(
      name: "First Delivery",
      quest_type: "delivery",
      requirements: '{"deliver": {"resource_id": 1, "quantity": 10}}',
      credit_reward: 500,
      repeatable: false
    )
    assert quest.valid?
  end

  # Transaction tests
  def test_transaction_creation
    player = SpaceTraders::Models::Player.create(username: "trader", credits: 10000)
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    station = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Station",
      type: "station",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    market = SpaceTraders::Models::Market.create(
      celestial_object_id: station.id,
      name: "Market"
    )
    fuel = SpaceTraders::Models::Resource.create(
      name: "Fuel",
      symbol: "FUEL",
      mass_per_unit: 1.0,
      volume_per_unit: 0.1
    )
    transaction = SpaceTraders::Models::Transaction.create(
      player_id: player.id,
      market_id: market.id,
      transaction_type: "buy",
      item_type: "Resource",
      item_id: fuel.id,
      quantity: 100,
      unit_price: 10.0,
      total_amount: 1000.0
    )
    assert transaction.valid?
  end

  # Association tests
  def test_player_ships_association
    player = SpaceTraders::Models::Player.create(username: "captain", credits: 10000)
    system = SpaceTraders::Models::StarSystem.create(name: "Test System")
    location = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    ship = SpaceTraders::Models::Ship.create(
      name: "Freighter",
      ship_class: "freighter",
      base_mass: 5000,
      max_acceleration: 5,
      cargo_capacity_mass: 10000,
      cargo_capacity_volume: 1000,
      max_hull_health: 200,
      base_price: 50000
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship.id,
      current_location_id: location.id,
      name: "My Freighter",
      state: "orbiting",
      hull_health: 200,
      fuel: 500
    )

    assert_equal 1, player.player_ships.count
    assert_equal player_ship.id, player.player_ships.first.id
  end

  def test_celestial_object_hierarchy
    system = SpaceTraders::Models::StarSystem.create(name: "Solar System")
    sun = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      name: "Sun",
      type: "star",
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0
    )
    earth = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      parent_id: sun.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 149597870.7,
      orbital_angle: 0,
      angular_velocity: 0.00001
    )
    moon = SpaceTraders::Models::CelestialObject.create(
      star_system_id: system.id,
      parent_id: earth.id,
      name: "Moon",
      type: "moon",
      orbital_radius: 384400,
      orbital_angle: 0,
      angular_velocity: 0.0001
    )

    assert_equal sun.id, earth.parent_id
    assert_equal earth.id, moon.parent_id
    assert_equal 1, sun.children.count
    assert_equal 1, earth.children.count
  end

  # Route tests
  def test_route_creation_and_validation
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    assert route.valid?
    assert route.id
  end

  def test_route_position_helpers
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 1000,
      start_y: 2000,
      accel_end_x: 100_000,
      accel_end_y: 20_000,
      coast_end_x: 200_000,
      coast_end_y: 40_000,
      end_x: 300_000,
      end_y: 60_000,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    assert_equal({ x: 1000, y: 2000 }, route.start_position)
    assert_equal({ x: 100_000, y: 20_000 }, route.accel_end_position)
    assert_equal({ x: 200_000, y: 40_000 }, route.coast_end_position)
    assert_equal({ x: 300_000, y: 60_000 }, route.end_position)
  end

  def test_route_tick_calculations
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    assert_equal 110, route.accel_end_tick
    assert_equal 120, route.coast_end_tick
    assert_equal 130, route.end_tick
    assert route.complete_at_tick?(130)
    assert route.complete_at_tick?(131)
    assert !route.complete_at_tick?(129)
  end

  def test_route_phase_determination
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    assert_equal :acceleration, route.phase_at_tick(100)
    assert_equal :acceleration, route.phase_at_tick(105)
    assert_equal :coast, route.phase_at_tick(110)
    assert_equal :coast, route.phase_at_tick(115)
    assert_equal :deceleration, route.phase_at_tick(120)
    assert_equal :deceleration, route.phase_at_tick(125)
    assert_equal :complete, route.phase_at_tick(130)
    assert_equal :complete, route.phase_at_tick(135)
  end

  def test_route_position_at_tick
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    # At start
    assert_equal({ x: 0, y: 0 }, route.position_at_tick(100))

    # Midway through acceleration (50% progress)
    pos = route.position_at_tick(105)
    assert_equal 50_000, pos[:x]

    # At accel end
    assert_equal({ x: 100_000, y: 0 }, route.position_at_tick(110))

    # Midway through coast
    pos = route.position_at_tick(115)
    assert_equal 150_000, pos[:x]

    # At coast end
    assert_equal({ x: 200_000, y: 0 }, route.position_at_tick(120))

    # Midway through deceleration
    pos = route.position_at_tick(125)
    assert_equal 250_000, pos[:x]

    # At end
    assert_equal({ x: 300_000, y: 0 }, route.position_at_tick(130))

    # After end
    assert_equal({ x: 300_000, y: 0 }, route.position_at_tick(135))
  end

  def test_route_velocity_at_tick
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    route = SpaceTraders::Models::Route.create(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 10,
      coast_end_tick_offset: 20,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    # During acceleration: v = a * t (offset 0), but capped at max_velocity
    assert_equal 0.0, route.velocity_at_tick(100)
    assert_equal 50.0, route.velocity_at_tick(105)  # 10.0 * 5

    # At boundary (tick 110), we're in coast phase
    # During coast: constant max velocity
    assert_equal 1000.0, route.velocity_at_tick(110)
    assert_equal 1000.0, route.velocity_at_tick(115)

    # During deceleration: decreases from max to 0
    # At coast_end (tick 120, offset 20): max velocity
    # At end (tick 130, offset 30): 0 velocity
    # Midpoint (tick 125, offset 25): 50% of max = 500
    assert_equal 500.0, route.velocity_at_tick(125)

    # After completion
    assert_equal 0.0, route.velocity_at_tick(130)
    assert_equal 0.0, route.velocity_at_tick(135)
  end

  def test_route_validation_tick_offset_order
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000,
      orbital_angle: 0.0
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "test",
      base_mass: 1000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 100.0,
      cargo_capacity_volume: 10.0,
      max_hull_health: 100.0,
      base_price: 1000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: planet.id,
      name: "Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 100.0
    )

    # Invalid: accel_end > coast_end
    route = SpaceTraders::Models::Route.new(
      player_ship_id: player_ship.id,
      start_x: 0,
      start_y: 0,
      accel_end_x: 100_000,
      accel_end_y: 0,
      coast_end_x: 200_000,
      coast_end_y: 0,
      end_x: 300_000,
      end_y: 0,
      start_tick: 100,
      accel_end_tick_offset: 20,  # Invalid: greater than coast_end
      coast_end_tick_offset: 10,
      end_tick_offset: 30,
      acceleration_rate: 10.0,
      max_velocity: 1000.0,
      fuel_required: 50.0
    )

    assert !route.valid?
    assert route.errors[:accel_end_tick_offset]
  end
end
