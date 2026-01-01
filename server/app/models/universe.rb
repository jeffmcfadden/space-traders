class Universe
  # Set up the complete game universe
  def self.reset!
    puts "Resetting universe..."

    # Clear existing data
    puts "  Removing existing celestial objects and star systems..."
    CelestialObject.destroy_all
    StarSystem.destroy_all

    # Create Sol system
    puts "  Creating Sol system..."
    create_sol_system

    puts "Universe reset complete!"
    print_summary
  end

  # Advance time by one tick, updating all celestial object positions
  # @param ticks [Integer] Number of ticks to advance (default: 1)
  def self.tick(ticks = 1)
    ticks.times do
      # Update celestial object positions
      CelestialObject.find_each do |obj|
        # Only update objects that have orbital motion
        if obj.angular_velocity && obj.angular_velocity > 0
          obj.update_orbital_position!(1)
        end
      end

      # Update game state tick
      game_state = GameState.instance
      if game_state
        game_state.update!(current_tick: game_state.current_tick + 1)

        # Update traveling ships
        CelestialNavigator.update_traveling_ships
      end
    end
  end

  def self.print_summary
    puts "\n=== Universe Summary ==="
    StarSystem.includes(:celestial_objects).each do |system|
      puts "\n#{system.name}:"

      # Group by type
      stars = system.celestial_objects.where(celestial_type: "star")
      planets = system.celestial_objects.where(celestial_type: "planet")
      moons = system.celestial_objects.where(celestial_type: "moon")

      puts "  Stars: #{stars.count}"
      stars.each { |s| puts "    - #{s.name}" }

      puts "  Planets: #{planets.count}"
      planets.each do |p|
        moon_count = p.children.count
        moon_text = moon_count > 0 ? " (#{moon_count} moons)" : ""
        puts "    - #{p.name}#{moon_text}"
      end

      puts "  Total moons: #{moons.count}"
    end
  end

  private

  def self.create_sol_system
    sol = StarSystem.create!(
      name: "Sol",
      description: "The Solar System - home to Earth and humanity"
    )

    # Create the Sun
    sun = CelestialObject.create!(
      star_system: sol,
      name: "Sun",
      celestial_type: "star",
      parent: nil,
      orbital_radius: 0,
      orbital_angle: 0,
      angular_velocity: 0,
      radius: 696_000,  # km
      mass: 1.989e30    # kg
    )

    # Helper to calculate angular velocity from orbital period (in Earth days)
    orbital_velocity = ->(days) { (2 * Math::PI) / (days * 24 * 60 * 60) }

    # Mercury
    mercury = CelestialObject.create!(
      star_system: sol,
      name: "Mercury",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 57_900_000,      # 57.9 million km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(88),
      radius: 2_439,
      mass: 3.285e23
    )

    # Venus
    venus = CelestialObject.create!(
      star_system: sol,
      name: "Venus",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 108_200_000,     # 108.2 million km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(225),
      radius: 6_051,
      mass: 4.867e24
    )

    # Earth
    earth = CelestialObject.create!(
      star_system: sol,
      name: "Earth",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 149_600_000,     # 149.6 million km (1 AU)
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(365.25),
      radius: 6_371,
      mass: 5.972e24
    )

    # Moon
    CelestialObject.create!(
      star_system: sol,
      name: "Moon",
      celestial_type: "moon",
      parent: earth,
      orbital_radius: 384_400,         # 384,400 km from Earth
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(27.3),
      radius: 1_737,
      mass: 7.342e22
    )

    # Mars
    mars = CelestialObject.create!(
      star_system: sol,
      name: "Mars",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 227_900_000,     # 227.9 million km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(687),
      radius: 3_389,
      mass: 6.39e23
    )

    # Phobos
    CelestialObject.create!(
      star_system: sol,
      name: "Phobos",
      celestial_type: "moon",
      parent: mars,
      orbital_radius: 9_376,           # 9,376 km from Mars
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(0.32),
      radius: 11,
      mass: 1.066e16
    )

    # Deimos
    CelestialObject.create!(
      star_system: sol,
      name: "Deimos",
      celestial_type: "moon",
      parent: mars,
      orbital_radius: 23_463,          # 23,463 km from Mars
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(1.26),
      radius: 6,
      mass: 1.476e15
    )

    # Jupiter
    jupiter = CelestialObject.create!(
      star_system: sol,
      name: "Jupiter",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 778_500_000,     # 778.5 million km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(4_333),
      radius: 69_911,
      mass: 1.898e27
    )

    # Io
    CelestialObject.create!(
      star_system: sol,
      name: "Io",
      celestial_type: "moon",
      parent: jupiter,
      orbital_radius: 421_700,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(1.77),
      radius: 1_821,
      mass: 8.932e22
    )

    # Europa
    CelestialObject.create!(
      star_system: sol,
      name: "Europa",
      celestial_type: "moon",
      parent: jupiter,
      orbital_radius: 671_100,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(3.55),
      radius: 1_560,
      mass: 4.8e22
    )

    # Ganymede
    CelestialObject.create!(
      star_system: sol,
      name: "Ganymede",
      celestial_type: "moon",
      parent: jupiter,
      orbital_radius: 1_070_400,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(7.15),
      radius: 2_634,
      mass: 1.482e23
    )

    # Callisto
    CelestialObject.create!(
      star_system: sol,
      name: "Callisto",
      celestial_type: "moon",
      parent: jupiter,
      orbital_radius: 1_882_700,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(16.69),
      radius: 2_410,
      mass: 1.076e23
    )

    # Saturn
    saturn = CelestialObject.create!(
      star_system: sol,
      name: "Saturn",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 1_434_000_000,   # 1.434 billion km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(10_759),
      radius: 58_232,
      mass: 5.683e26
    )

    # Titan
    CelestialObject.create!(
      star_system: sol,
      name: "Titan",
      celestial_type: "moon",
      parent: saturn,
      orbital_radius: 1_221_870,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(15.95),
      radius: 2_574,
      mass: 1.345e23
    )

    # Uranus
    uranus = CelestialObject.create!(
      star_system: sol,
      name: "Uranus",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 2_871_000_000,   # 2.871 billion km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(30_687),
      radius: 25_362,
      mass: 8.681e25
    )

    # Neptune
    neptune = CelestialObject.create!(
      star_system: sol,
      name: "Neptune",
      celestial_type: "planet",
      parent: sun,
      orbital_radius: 4_495_000_000,   # 4.495 billion km
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(60_190),
      radius: 24_622,
      mass: 1.024e26
    )

    # Triton
    CelestialObject.create!(
      star_system: sol,
      name: "Triton",
      celestial_type: "moon",
      parent: neptune,
      orbital_radius: 354_800,
      orbital_angle: rand * 2 * Math::PI,
      angular_velocity: orbital_velocity.call(5.88),
      radius: 1_353,
      mass: 2.14e22
    )
  end
end
