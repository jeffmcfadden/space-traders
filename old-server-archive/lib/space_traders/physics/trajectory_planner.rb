require_relative "orbital_calculator"
require_relative "travel_calculator"
require_relative "fuel_calculator"

module SpaceTraders
  module Physics
    # High-level route planner for ship travel
    # Integrates orbital mechanics and travel calculations
    class TrajectoryPlanner
      # Result object for trajectory planning
      TrajectoryPlan = Struct.new(
        :feasible,             # Boolean: can the ship make this journey?
        :distance,             # Distance in km
        :travel_plan,          # TravelCalculator::TravelPlan object
        :arrival_tick,         # Tick when ship arrives
        :fuel_check,           # Hash with fuel info
        :errors                # Array of error messages if not feasible
      )

      # Result object for moving target calculation
      MovingTargetResult = Struct.new(
        :start_position,       # Hash { x: Integer, y: Integer } in km
        :end_position,         # Hash { x: Integer, y: Integer } in km
        :travel_plan,          # TravelCalculator::TravelPlan object
        :total_ticks,          # Total ticks for journey
        :converged,            # Boolean: did calculation converge?
        :iterations            # Number of iterations used
      )

      # Maximum iterations for destination position convergence
      # Gameplay constraint: Journeys > 200 simulated days are acceptable to reject
      # At 100-500x simulation speed, this keeps real-time travel under ~10-48 hours
      MAX_ITERATIONS = 12

      # Acceptable error margin in km for destination position
      POSITION_TOLERANCE = 250.0  # 250 km

      # Plan a trajectory from current location to destination
      # @param player_ship [PlayerShip] The ship making the journey
      # @param destination [CelestialObject] Destination object
      # @param current_tick [Integer] Current game tick
      # @param coast_distance [Float] Optional coast distance in km
      # @return [TrajectoryPlan] Complete trajectory plan
      def self.plan_trajectory(player_ship:, destination:, current_tick:, coast_distance: 0.0)
        errors = []

        # Validate ship state
        unless player_ship.orbiting?
          errors << "Ship must be in orbiting state to initiate travel"
        end

        # Get current and destination positions
        current_location = player_ship.current_location

        # Calculate distance
        distance = OrbitalCalculator.distance_between(current_location, destination)

        # Get ship capabilities
        ship = player_ship.ship
        engines = get_ship_engines(player_ship)

        if engines.empty?
          errors << "Ship has no engines equipped"
          return TrajectoryPlan.new(false, distance, nil, nil, nil, errors)
        end

        # Calculate thrust and efficiency
        total_thrust = FuelCalculator.total_thrust(engines)
        engine_efficiency = FuelCalculator.combined_efficiency(engines)

        # Calculate ship mass
        equipment_mass = calculate_equipment_mass(player_ship)
        cargo_mass = player_ship.cargo_mass
        fuel_mass = player_ship.fuel

        total_mass = TravelCalculator.total_ship_mass(
          ship,
          equipment_mass,
          cargo_mass,
          fuel_mass
        )

        # Calculate travel plan
        begin
          travel_plan = TravelCalculator.calculate_travel(
            distance: distance,
            ship_mass: total_mass,
            total_thrust: total_thrust,
            max_acceleration: ship.max_acceleration,
            engine_efficiency: engine_efficiency,
            coast_distance: coast_distance
          )
        rescue ArgumentError => e
          errors << "Travel calculation error: #{e.message}"
          return TrajectoryPlan.new(false, distance, nil, nil, nil, errors)
        end

        # Check fuel availability
        fuel_check = {
          required: travel_plan.fuel_required,
          available: player_ship.fuel,
          sufficient: player_ship.fuel >= travel_plan.fuel_required
        }

        unless fuel_check[:sufficient]
          errors << "Insufficient fuel: #{fuel_check[:required].round(2)} kg required, #{fuel_check[:available].round(2)} kg available"
        end

        # Calculate arrival tick
        arrival_tick = TravelCalculator.arrival_tick(
          current_tick,
          travel_plan.total_time
        )

        # Determine if trajectory is feasible
        feasible = errors.empty?

        TrajectoryPlan.new(
          feasible,
          distance,
          travel_plan,
          arrival_tick,
          fuel_check,
          errors
        )
      end

      # Calculate trip accounting for moving target (orbital motion during travel)
      # Iteratively converges on destination position
      # @param player_ship [PlayerShip] The ship making the journey
      # @param destination [CelestialObject] Destination object
      # @param current_tick [Integer] Current game tick
      # @param coast_distance [Float] Optional coast distance in km
      # @return [MovingTargetResult] Complete calculation result
      def self.calculate_moving_target_trip(player_ship:, destination:, current_tick:, coast_distance: 0.0)
        # Get starting position
        current_location = player_ship.current_location
        start_pos = OrbitalCalculator.absolute_position(current_location)

        # Get ship capabilities
        ship = player_ship.ship
        engines = get_ship_engines(player_ship)

        raise "Ship has no engines equipped" if engines.empty?

        total_thrust = FuelCalculator.total_thrust(engines)
        engine_efficiency = FuelCalculator.combined_efficiency(engines)
        equipment_mass = calculate_equipment_mass(player_ship)
        total_mass = TravelCalculator.total_ship_mass(
          ship,
          equipment_mass,
          player_ship.cargo_mass,
          player_ship.fuel
        )

        # Initial estimate: destination position now
        dest_pos = OrbitalCalculator.absolute_position(destination)
        distance = OrbitalCalculator.distance_between_positions(start_pos, dest_pos)

        # Calculate initial travel plan
        travel_plan = TravelCalculator.calculate_travel(
          distance: distance,
          ship_mass: total_mass,
          total_thrust: total_thrust,
          max_acceleration: ship.max_acceleration,
          engine_efficiency: engine_efficiency,
          coast_distance: coast_distance
        )
        travel_time = travel_plan.total_time

        # Iterate to find where destination will be when ship arrives
        converged = false
        iterations = 0

        MAX_ITERATIONS.times do |iteration|
          iterations = iteration + 1

          # Calculate where destination will be after travel_time
          predicted_angle = destination.orbital_angle
          if destination.angular_velocity && destination.angular_velocity != 0
            predicted_angle = OrbitalCalculator.update_angle(
              destination.orbital_angle,
              destination.angular_velocity,
              travel_time
            )
          end

          # Calculate predicted position (rounded to km)
          predicted_pos = if destination.parent_id
            parent_pos = OrbitalCalculator.absolute_position(destination.parent)
            x_offset = destination.orbital_radius * Math.cos(predicted_angle)
            y_offset = destination.orbital_radius * Math.sin(predicted_angle)
            {
              x: (parent_pos[:x] + x_offset).round,
              y: (parent_pos[:y] + y_offset).round
            }
          else
            { x: 0, y: 0 }  # Star at origin
          end

          # Calculate distance to predicted position
          distance = OrbitalCalculator.distance_between_positions(start_pos, predicted_pos)

          # Recalculate travel time to this position
          new_travel_plan = TravelCalculator.calculate_travel(
            distance: distance,
            ship_mass: total_mass,
            total_thrust: total_thrust,
            max_acceleration: ship.max_acceleration,
            engine_efficiency: engine_efficiency,
            coast_distance: coast_distance
          )

          # Check convergence
          pos_diff = OrbitalCalculator.distance_between_positions(dest_pos, predicted_pos)

          if pos_diff < POSITION_TOLERANCE
            converged = true
            dest_pos = predicted_pos
            travel_plan = new_travel_plan
            break
          end

          # Update for next iteration
          dest_pos = predicted_pos
          travel_time = new_travel_plan.total_time
          travel_plan = new_travel_plan
        end

        # Calculate total ticks
        total_ticks = TravelCalculator.arrival_tick(
          current_tick,
          travel_plan.total_time
        ) - current_tick

        MovingTargetResult.new(
          start_pos,
          dest_pos,
          travel_plan,
          total_ticks,
          converged,
          iterations
        )
      end

      private

      # Get engine data from player ship equipment
      # @param player_ship [PlayerShip]
      # @return [Array<Hash>] Array of { thrust: Float, efficiency: Float }
      def self.get_ship_engines(player_ship)
        player_ship.equipment_dataset
          .where(equipment_type: "Engine")
          .all
          .map do |equipment|
            engine = equipment.equipment
            {
              thrust: engine.thrust,
              efficiency: engine.efficiency
            }
          end
      end

      # Calculate total equipment mass
      # @param player_ship [PlayerShip]
      # @return [Float] Total equipment mass in kg
      def self.calculate_equipment_mass(player_ship)
        total_mass = 0.0

        player_ship.equipment_dataset.each do |equip|
          case equip.equipment_type
          when "Engine"
            total_mass += equip.equipment.mass
          when "Armor"
            total_mass += equip.equipment.mass
          when "Item"
            total_mass += equip.equipment.mass
          end
        end

        total_mass
      end
    end
  end
end
