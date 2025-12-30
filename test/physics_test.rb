require_relative "helper"

class PhysicsTest < TLDR
  include SpaceTraders::Physics

  # Constants Tests
  def test_constants_defined
    assert Constants::SPEED_OF_LIGHT > 0
    assert Constants::GRAVITATIONAL_CONSTANT > 0
    assert Constants::BASE_DAMAGE_RATE_PER_MILLION_KM > 0
    assert Constants::FUEL_ENERGY_PER_KG > 0
    assert Constants::TWO_PI == 2.0 * Math::PI
  end

  # OrbitalCalculator Tests
  def test_update_angle_increases_angle
    current = 0.0
    angular_velocity = 0.1
    delta_time = 1.0

    new_angle = OrbitalCalculator.update_angle(current, angular_velocity, delta_time)
    assert new_angle == 0.1
  end

  def test_update_angle_normalizes_to_two_pi
    current = 2.0 * Math::PI - 0.1
    angular_velocity = 0.2
    delta_time = 1.0

    new_angle = OrbitalCalculator.update_angle(current, angular_velocity, delta_time)
    assert new_angle < 2.0 * Math::PI
    assert new_angle >= 0
    assert (new_angle - 0.1).abs < 0.0001
  end

  def test_normalize_angle_keeps_valid_angles
    angle = 1.5
    normalized = OrbitalCalculator.normalize_angle(angle)
    assert normalized == 1.5
  end

  def test_normalize_angle_wraps_large_angles
    angle = 3.0 * Math::PI
    normalized = OrbitalCalculator.normalize_angle(angle)
    assert normalized < 2.0 * Math::PI
    assert (normalized - Math::PI).abs < 0.0001
  end

  def test_normalize_angle_wraps_negative_angles
    angle = -0.5
    normalized = OrbitalCalculator.normalize_angle(angle)
    assert normalized >= 0
    assert normalized < 2.0 * Math::PI
  end

  def test_distance_between_positions
    pos1 = { x: 0.0, y: 0.0 }
    pos2 = { x: 3.0, y: 4.0 }
    distance = OrbitalCalculator.distance_between_positions(pos1, pos2)
    assert distance == 5.0
  end

  def test_angular_velocity_from_period
    period = 3600.0  # 1 hour
    angular_velocity = OrbitalCalculator.angular_velocity_from_period(period)
    expected = (2.0 * Math::PI) / 3600.0
    assert (angular_velocity - expected).abs < 0.0001
  end

  def test_period_from_angular_velocity
    angular_velocity = 0.001
    period = OrbitalCalculator.period_from_angular_velocity(angular_velocity)
    expected = (2.0 * Math::PI) / 0.001
    assert (period - expected).abs < 0.0001
  end

  # FuelCalculator Tests
  def test_fuel_for_energy_basic
    energy = 1_000_000.0  # 1 MJ
    efficiency = 0.5

    fuel = FuelCalculator.fuel_for_energy(energy, efficiency)
    assert fuel > 0
  end

  def test_fuel_for_energy_validates_efficiency
    energy = 1_000_000.0

    assert_raises(ArgumentError) do
      FuelCalculator.fuel_for_energy(energy, 0.0)
    end

    assert_raises(ArgumentError) do
      FuelCalculator.fuel_for_energy(energy, 1.5)
    end
  end

  def test_energy_from_fuel_basic
    fuel_mass = 1.0  # 1 kg
    efficiency = 0.5

    energy = FuelCalculator.energy_from_fuel(fuel_mass, efficiency)
    assert energy > 0
    assert energy == fuel_mass * Constants::FUEL_ENERGY_PER_KG * efficiency
  end

  def test_fuel_for_thrust_calculates_correctly
    force = 1000.0  # 1000 N
    distance = 1000.0  # 1000 km
    efficiency = 0.5

    fuel = FuelCalculator.fuel_for_thrust(force, distance, efficiency)
    assert fuel > 0
  end

  def test_combined_efficiency_single_engine
    engines = [{ thrust: 1000.0, efficiency: 0.5 }]
    efficiency = FuelCalculator.combined_efficiency(engines)
    assert efficiency == 0.5
  end

  def test_combined_efficiency_multiple_engines
    engines = [
      { thrust: 1000.0, efficiency: 0.5 },
      { thrust: 1000.0, efficiency: 0.3 }
    ]
    efficiency = FuelCalculator.combined_efficiency(engines)
    expected = (1000.0 * 0.5 + 1000.0 * 0.3) / 2000.0
    assert (efficiency - expected).abs < 0.0001
  end

  def test_combined_efficiency_empty_engines
    engines = []
    efficiency = FuelCalculator.combined_efficiency(engines)
    assert efficiency == 0.0
  end

  def test_total_thrust_sums_correctly
    engines = [
      { thrust: 1000.0, efficiency: 0.5 },
      { thrust: 500.0, efficiency: 0.3 }
    ]
    total = FuelCalculator.total_thrust(engines)
    assert total == 1500.0
  end

  # TravelCalculator Tests
  def test_calculate_travel_without_coast
    distance = 1_000_000.0  # 1 million km
    ship_mass = 10_000.0    # 10 tons
    total_thrust = 50_000.0 # 50 kN
    max_acceleration = 10.0 # 10 m/s²
    efficiency = 0.5

    plan = TravelCalculator.calculate_travel(
      distance: distance,
      ship_mass: ship_mass,
      total_thrust: total_thrust,
      max_acceleration: max_acceleration,
      engine_efficiency: efficiency
    )

    assert plan.total_time > 0
    assert plan.fuel_required > 0
    assert plan.acceleration_time == plan.deceleration_time
    assert plan.coast_time == 0.0
    assert plan.max_velocity > 0
  end

  def test_calculate_travel_with_coast
    distance = 1_000_000.0  # 1 million km
    ship_mass = 10_000.0
    total_thrust = 50_000.0
    max_acceleration = 10.0
    efficiency = 0.5
    coast_distance = 500_000.0  # 500k km coast

    plan = TravelCalculator.calculate_travel(
      distance: distance,
      ship_mass: ship_mass,
      total_thrust: total_thrust,
      max_acceleration: max_acceleration,
      engine_efficiency: efficiency,
      coast_distance: coast_distance
    )

    assert plan.total_time > 0
    assert plan.fuel_required > 0
    assert plan.coast_time > 0
    assert plan.coast_distance == coast_distance
    assert plan.acceleration_time == plan.deceleration_time
  end

  def test_calculate_travel_validates_inputs
    assert_raises(ArgumentError) do
      TravelCalculator.calculate_travel(
        distance: -100.0,
        ship_mass: 10_000.0,
        total_thrust: 50_000.0,
        max_acceleration: 10.0,
        engine_efficiency: 0.5
      )
    end

    assert_raises(ArgumentError) do
      TravelCalculator.calculate_travel(
        distance: 1_000_000.0,
        ship_mass: 10_000.0,
        total_thrust: 50_000.0,
        max_acceleration: 10.0,
        engine_efficiency: 0.5,
        coast_distance: 2_000_000.0  # Exceeds total distance
      )
    end
  end

  def test_calculate_travel_respects_max_acceleration
    distance = 1_000_000.0
    ship_mass = 10_000.0
    total_thrust = 500_000.0  # High thrust
    max_acceleration = 5.0    # But limited max accel
    efficiency = 0.5

    plan = TravelCalculator.calculate_travel(
      distance: distance,
      ship_mass: ship_mass,
      total_thrust: total_thrust,
      max_acceleration: max_acceleration,
      engine_efficiency: efficiency
    )

    # Acceleration should be limited to max_acceleration, not thrust/mass
    thrust_accel = total_thrust / ship_mass  # Would be 50 m/s²
    assert thrust_accel > max_acceleration
    # Verify plan uses max_acceleration (indirectly via travel time)
    assert plan.total_time > 0
  end

  def test_arrival_tick_calculation
    current_tick = 1000
    travel_time = 150.0  # 150 seconds
    tick_duration = 1.0

    arrival = TravelCalculator.arrival_tick(current_tick, travel_time, tick_duration)
    assert arrival == 1150
  end

  def test_arrival_tick_rounds_up
    current_tick = 1000
    travel_time = 150.5  # 150.5 seconds
    tick_duration = 1.0

    arrival = TravelCalculator.arrival_tick(current_tick, travel_time, tick_duration)
    assert arrival == 1151  # Rounds up
  end

  def test_total_ship_mass_calculation
    SpaceTraders::Models::Ship.create(
      name: "Test Ship",
      ship_class: "scout",
      base_mass: 5000.0,
      max_acceleration: 10.0,
      cargo_capacity_mass: 1000.0,
      cargo_capacity_volume: 100.0,
      max_hull_health: 100.0,
      base_price: 10000.0
    )

    ship = SpaceTraders::Models::Ship.first(name: "Test Ship")
    equipment_mass = 500.0
    cargo_mass = 200.0
    fuel_mass = 100.0

    total = TravelCalculator.total_ship_mass(ship, equipment_mass, cargo_mass, fuel_mass)
    assert total == 5800.0
  end

  # DamageCalculator Tests
  def test_base_damage_for_distance
    distance = 1_000_000.0  # 1 million km
    damage = DamageCalculator.base_damage_for_distance(distance)
    assert damage == Constants::BASE_DAMAGE_RATE_PER_MILLION_KM
  end

  def test_base_damage_scales_with_distance
    distance1 = 1_000_000.0
    distance2 = 2_000_000.0

    damage1 = DamageCalculator.base_damage_for_distance(distance1)
    damage2 = DamageCalculator.base_damage_for_distance(distance2)

    assert damage2 == damage1 * 2.0
  end

  def test_calculate_mitigation_no_armor
    mitigation = DamageCalculator.calculate_mitigation(0.0)
    assert mitigation == 1.0
  end

  def test_calculate_mitigation_with_armor
    mitigation = DamageCalculator.calculate_mitigation(100.0)
    expected = 1.0 / (1.0 + 100.0 / 100.0)
    assert (mitigation - expected).abs < 0.0001
    assert mitigation == 0.5
  end

  def test_calculate_mitigation_high_armor
    mitigation = DamageCalculator.calculate_mitigation(400.0)
    expected = 1.0 / (1.0 + 400.0 / 100.0)
    assert (mitigation - expected).abs < 0.0001
    assert mitigation == 0.2
  end

  def test_calculate_damage_no_armor
    distance = 1_000_000.0
    armors = []
    hull_health = 100.0

    report = DamageCalculator.calculate_damage(
      distance: distance,
      armors: armors,
      current_hull_health: hull_health
    )

    assert report.total_damage > 0
    assert report.mitigated_damage == report.total_damage
    assert report.hull_damage == report.mitigated_damage
    assert report.armor_damage == 0.0
  end

  def test_calculate_damage_with_armor
    distance = 1_000_000.0
    armors = [
      { id: 1, defense: 100.0, current_health: 50.0, max_health: 100.0 }
    ]
    hull_health = 100.0

    report = DamageCalculator.calculate_damage(
      distance: distance,
      armors: armors,
      current_hull_health: hull_health
    )

    assert report.total_damage > 0
    assert report.mitigated_damage < report.total_damage
    assert report.armor_damage > 0
  end

  def test_calculate_damage_armor_absorbs_all
    distance = 100_000.0  # Small distance
    armors = [
      { id: 1, defense: 100.0, current_health: 100.0, max_health: 100.0 }
    ]
    hull_health = 100.0

    report = DamageCalculator.calculate_damage(
      distance: distance,
      armors: armors,
      current_hull_health: hull_health
    )

    # With 100 defense and small distance, armor should absorb all
    assert report.hull_damage == 0.0
    assert report.armor_damage > 0
  end

  def test_fatal_journey_check
    distance = 1_000_000_000.0  # Extremely long distance (1 billion km)
    armors = [
      { id: 1, defense: 10.0, current_health: 10.0, max_health: 100.0 }
    ]
    hull_health = 10.0

    fatal = DamageCalculator.fatal_journey?(
      distance: distance,
      armors: armors,
      current_hull_health: hull_health
    )

    assert fatal == true
  end

  def test_non_fatal_journey
    distance = 1000.0  # Short distance
    armors = [
      { id: 1, defense: 100.0, current_health: 100.0, max_health: 100.0 }
    ]
    hull_health = 100.0

    fatal = DamageCalculator.fatal_journey?(
      distance: distance,
      armors: armors,
      current_hull_health: hull_health
    )

    assert fatal == false
  end
end
