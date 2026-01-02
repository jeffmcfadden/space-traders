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
        :distance,             # Distance in km
        :travel_plan,          # TravelCalculator::TravelPlan object
        :arrival_time          # Time when ship arrives (in seconds)
      )

      # Result object for moving target calculation
      MovingTargetResult = Struct.new(
        :start_position,       # Position object representing start location
        :end_position,         # Position object representing arrival location
        :travel_plan,          # TravelCalculator::TravelPlan object
        :total_time,           # Total time for journey in seconds
        :converged,            # Boolean: did calculation converge?
        :iterations            # Number of iterations used
      )

      # Maximum iterations for destination position convergence
      # Gameplay constraint: Journeys > 200 simulated days are acceptable to reject
      # At 100-500x simulation speed, this keeps real-time travel under ~10-48 hours
      MAX_ITERATIONS = 12

      # Acceptable error margin in km for destination position
      POSITION_TOLERANCE = 250.0  # 250 km

      # Plan a trajectory from current location to destination (simplified)
      # @param player_ship [PlayerShip] The ship making the journey
      # @param destination [CelestialObject] Destination object
      # @param current_time [Numeric] Current game time in seconds
      # @param acceleration [Float] Acceleration rate in km/s² (default: 0.01)
      # @return [TrajectoryPlan] Complete trajectory plan
      def self.plan_trajectory(player_ship:, destination:, current_time:, acceleration: 0.01)
        # Get current and destination positions
        current_location = player_ship.current_location

        # Calculate distance
        distance = OrbitalCalculator.distance_between(current_location, destination)

        # Calculate travel plan with constant acceleration
        travel_plan = TravelCalculator.calculate_travel(
          distance: distance,
          acceleration: acceleration
        )

        # Calculate arrival time
        arrival_time = TravelCalculator.arrival_time(
          current_time,
          travel_plan.total_time
        )

        TrajectoryPlan.new(
          distance,
          travel_plan,
          arrival_time
        )
      end

      # Calculate trip accounting for moving target (orbital motion during travel) - simplified
      # Iteratively converges on destination position
      #
      # Can be called in two ways:
      #
      # 1. With a CelestialObject (handles complex parent orbits automatically):
      #    calculate_moving_target_trip(
      #      player_ship: ship,
      #      destination: planet,
      #      current_time: time
      #    )
      #
      # 2. With an Orbit directly (for simple orbits without parents or custom trajectories):
      #    calculate_moving_target_trip(
      #      player_ship: ship,
      #      destination_position: position,
      #      destination_orbit: orbit,
      #      destination_angle: Math::PI / 4,
      #      current_time: time
      #    )
      #
      # @param player_ship [PlayerShip] The ship making the journey
      # @param destination_position [Position] Current absolute position of the destination
      # @param destination_orbit [Orbit] Orbit describing the destination's motion
      # @param destination_angle [Numeric] Current angle in the orbit (radians)
      # @param current_time [Numeric] Current game time in seconds
      # @param acceleration [Float] Acceleration rate in km/s² (default: 0.01)
      # @param destination [CelestialObject, nil] CelestialObject (recommended for objects with parents)
      # @return [MovingTargetResult] Complete calculation result
      def self.calculate_moving_target_trip(
        player_ship:,
        destination_position: nil,
        destination_orbit: nil,
        destination_angle: nil,
        current_time:,
        acceleration: 0.01,
        destination: nil
      )
        # Determine which mode we're in
        using_celestial_object = !destination.nil?

        if using_celestial_object
          # Mode 1: CelestialObject provided (handles parent orbits correctly)
          destination_position = destination.absolute_position
          destination_orbit = destination.orbit
          destination_angle = destination.orbital_angle

          # Define a prediction function that handles parent orbits
          predict_position = ->(travel_time) { destination.position_in(travel_time) }
        else
          # Mode 2: Orbit provided directly (assumes orbit is in absolute coordinates)
          raise ArgumentError, "destination_position is required when not using destination" unless destination_position
          raise ArgumentError, "destination_orbit is required when not using destination" unless destination_orbit
          raise ArgumentError, "destination_angle is required when not using destination" unless destination_angle

          # Define a prediction function using the orbit directly
          predict_position = ->(travel_time) do
            destination_orbit.position_after_time(
              current_angle: destination_angle,
              seconds: travel_time
            )
          end
        end

        # Get starting position
        current_location = player_ship.current_location
        start_pos = OrbitalCalculator.absolute_position(current_location)

        # Initial estimate: destination position now
        dest_pos = destination_position
        distance = start_pos.distance_to(dest_pos)

        # Calculate initial travel plan
        travel_plan = TravelCalculator.calculate_travel(
          distance: distance,
          acceleration: acceleration
        )
        travel_time = travel_plan.total_time

        # Iterate to find where destination will be when ship arrives
        converged = false
        iterations = 0

        MAX_ITERATIONS.times do |iteration|
          iterations = iteration + 1

          # Calculate where destination will be after travel_time
          predicted_pos = predict_position.call(travel_time)

          # Calculate distance to predicted position
          distance = start_pos.distance_to(predicted_pos)

          # Recalculate travel time to this position
          new_travel_plan = TravelCalculator.calculate_travel(
            distance: distance,
            acceleration: acceleration
          )

          # Check convergence
          pos_diff = dest_pos.distance_to(predicted_pos)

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

        # Total travel time is already in seconds
        total_time = travel_plan.total_time

        MovingTargetResult.new(
          start_pos,
          dest_pos,
          travel_plan,
          total_time,
          converged,
          iterations
        )
      end
    end
  end
end
