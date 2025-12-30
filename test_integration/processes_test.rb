require_relative "helper"
require_relative "../lib/space_traders/processes/main_loop"
require_relative "../lib/space_traders/processes/api_server"
require_relative "../lib/space_traders/processes/trip_calculation_server"
require "rack/test"

class ProcessesTest < TLDR
  include Rack::Test::Methods

  def app
    SpaceTraders::Processes::APIServer
  end

  # MainLoop Tests
  def test_main_loop_initialization
    main_loop = SpaceTraders::Processes::MainLoop.new(tick_rate: 1.0)
    assert main_loop.tick_rate == 1.0
    assert main_loop.running? == false
  end

  def test_main_loop_can_be_stopped
    main_loop = SpaceTraders::Processes::MainLoop.new(tick_rate: 1.0)

    # Start in a thread so we can stop it
    thread = Thread.new { main_loop.start }
    sleep 0.1  # Let it start

    assert main_loop.running? == true

    main_loop.stop
    thread.join(2)  # Wait up to 2 seconds

    assert main_loop.running? == false
  end

  def test_main_loop_processes_ticks
    # Create initial game state
    game_state = SpaceTraders::Models::GameState.create(
      current_tick: 0,
      tick_rate: 1.0,
      status: "running"
    )

    main_loop = SpaceTraders::Processes::MainLoop.new(tick_rate: 0.1)  # Fast for testing

    thread = Thread.new { main_loop.start }
    sleep 0.3  # Let it process a few ticks

    main_loop.stop
    thread.join(2)

    # Game state should have advanced
    game_state.refresh
    assert game_state.current_tick > 0
  end

  # APIServer Tests
  def test_api_server_health_check
    get "/health"

    assert last_response.ok?
    data = Oj.load(last_response.body)
    assert data["status"] == "ok"
    assert data["timestamp"].is_a?(Integer)
  end

  def test_api_server_get_game_state
    # Create game state
    SpaceTraders::Models::GameState.create(
      current_tick: 100,
      tick_rate: 1.0,
      status: "running"
    )

    get "/game/state"

    assert last_response.ok?
    data = Oj.load(last_response.body)
    assert data["current_tick"] == 100
    assert data["status"] == "running"
  end

  def test_api_server_request_trip_calculation
    # Create necessary data
    player = SpaceTraders::Models::Player.create(username: "test_player", credits: 10000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Sol")
    earth = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 149_600_000.0,
      orbital_angle: 0.0,
      angular_velocity: 0.0000002
    )
    mars = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Mars",
      type: "planet",
      orbital_radius: 227_900_000.0,
      orbital_angle: 1.0,
      angular_velocity: 0.0000001
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Scout",
      ship_class: "scout",
      base_mass: 5000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 1000.0,
      cargo_capacity_volume: 100.0,
      max_hull_health: 100.0,
      base_price: 10000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: earth.id,
      name: "Test Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 1000.0
    )

    post "/trips/calculate", Oj.dump({
      player_ship_id: player_ship.id,
      destination_id: mars.id,
      coast_distance: 0.0
    }), { "CONTENT_TYPE" => "application/json" }

    assert last_response.status == 201
    data = Oj.load(last_response.body)
    assert data["id"].is_a?(Integer)
    assert data["status"] == "pending"
  end

  def test_api_server_submit_trip_solution
    # Create trip calculation
    player = SpaceTraders::Models::Player.create(username: "test_player", credits: 10000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Sol")
    earth = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Earth",
      type: "planet",
      orbital_radius: 149_600_000.0,
      orbital_angle: 0.0,
      angular_velocity: 0.0000002
    )
    mars = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Mars",
      type: "planet",
      orbital_radius: 227_900_000.0,
      orbital_angle: 1.0,
      angular_velocity: 0.0000001
    )
    ship_class = SpaceTraders::Models::Ship.create(
      name: "Scout",
      ship_class: "scout",
      base_mass: 5000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 1000.0,
      cargo_capacity_volume: 100.0,
      max_hull_health: 100.0,
      base_price: 10000.0
    )
    player_ship = SpaceTraders::Models::PlayerShip.create(
      player_id: player.id,
      ship_id: ship_class.id,
      current_location_id: earth.id,
      name: "Test Ship",
      state: "orbiting",
      hull_health: 100.0,
      fuel: 1000.0
    )

    trip_calc = SpaceTraders::Models::TripCalculation.create(
      player_ship_id: player_ship.id,
      destination_id: mars.id,
      coast_distance: 0.0,
      status: "calculating"
    )

    solution_data = {
      player_ship_id: player_ship.id,
      total_distance: 78_300_000.0,
      total_ticks: 1000,
      fuel_required: 100.0,
      start_x: 149_600_000.0,
      start_y: 0.0,
      end_x: 227_900_000.0,
      end_y: 0.0,
      acceleration: 5.0,
      max_velocity: 10000.0,
      acceleration_distance: 39_150_000.0,
      acceleration_time: 500.0,
      coast_distance: 0.0,
      coast_time: 0.0,
      deceleration_distance: 39_150_000.0,
      deceleration_time: 500.0
    }

    post "/trips/#{trip_calc.id}/solution", Oj.dump(solution_data), { "CONTENT_TYPE" => "application/json" }

    assert last_response.status == 201
    data = Oj.load(last_response.body)
    assert data["id"].is_a?(Integer)
    assert data["trip_calculation_id"] == trip_calc.id

    # Verify calculation marked as completed
    trip_calc.refresh
    assert trip_calc.completed?
  end

  # TripCalculationServer Tests
  def test_trip_calculation_server_initialization
    calculator = SpaceTraders::Processes::TripCalculationServer.new(check_rate: 0.5, api_port: 4567)
    assert calculator.check_rate == 0.5
    assert calculator.api_port == 4567
    assert calculator.running? == false
  end

  def test_trip_calculation_server_can_be_stopped
    calculator = SpaceTraders::Processes::TripCalculationServer.new(check_rate: 0.5)

    thread = Thread.new { calculator.start }
    sleep 0.1  # Let it start

    assert calculator.running? == true

    calculator.stop
    thread.join(2)

    assert calculator.running? == false
  end

  # Model Tests
  def test_trip_calculation_status_methods
    player = SpaceTraders::Models::Player.create(username: "test", credits: 1000.0)
    star = SpaceTraders::Models::StarSystem.create(name: "Test System")
    planet = SpaceTraders::Models::CelestialObject.create(
      star_system_id: star.id,
      name: "Test Planet",
      type: "planet",
      orbital_radius: 1000.0,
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

    trip = SpaceTraders::Models::TripCalculation.create(
      player_ship_id: player_ship.id,
      destination_id: planet.id,
      status: "pending"
    )

    assert trip.pending? == true
    assert trip.calculating? == false

    trip.mark_calculating!
    assert trip.pending? == false
    assert trip.calculating? == true

    trip.mark_completed!
    assert trip.completed? == true

    trip.update(status: "pending")
    trip.mark_failed!("Test error")
    assert trip.failed? == true
    assert trip.error_message == "Test error"
  end
end
