require "logger"

module SpaceTraders
  module Processes
    # MainLoop process - handles game tick events
    # Responsible for updating game state each tick
    class MainLoop
      attr_reader :logger, :running, :tick_rate

      def initialize(tick_rate: 1.0, logger: nil)
        @tick_rate = tick_rate  # seconds per tick
        @logger = logger || Logger.new($stdout)
        @running = false
        @game_state = nil
      end

      # Start the main loop
      def start
        @logger.info "MainLoop starting with tick rate: #{@tick_rate}s"
        @running = true

        # Initialize or load game state
        init_game_state

        # Main game loop
        while @running
          tick_start = Time.now

          begin
            process_tick
          rescue => e
            @logger.error "Error processing tick: #{e.message}"
            @logger.error e.backtrace.join("\n")
          end

          # Sleep for remaining tick time
          elapsed = Time.now - tick_start
          sleep_time = @tick_rate - elapsed
          sleep(sleep_time) if sleep_time > 0
        end

        @logger.info "MainLoop stopped"
      end

      # Stop the main loop gracefully
      def stop
        @logger.info "MainLoop stopping..."
        @running = false
      end

      # Check if running
      def running?
        @running
      end

      private

      # Initialize game state
      def init_game_state
        @game_state = Models::GameState.instance
        unless @game_state
          @logger.info "Creating initial game state"
          @game_state = Models::GameState.create(
            current_tick: 0,
            status: "running"
          )
        end

        @logger.info "Game state loaded: tick #{@game_state.current_tick}, status: #{@game_state.status}"
      end

      # Process a single tick
      def process_tick
        return unless @game_state.running?

        Database.connection.transaction do
          # Increment tick
          @game_state.tick!

          current_tick = @game_state.current_tick
          @logger.debug "Processing tick #{current_tick}"

          # Update celestial object positions
          update_celestial_positions

          # Process traveling ships
          process_traveling_ships(current_tick)

          # TODO: Process other game state updates
          # - Mining ships
          # - Market dynamics
          # - Quest completions
        end
      end

      # Update orbital positions of all celestial objects
      def update_celestial_positions
        Models::CelestialObject.where(Sequel.~(angular_velocity: nil)).each do |obj|
          next if obj.angular_velocity.nil? || obj.angular_velocity == 0

          new_angle = Physics::OrbitalCalculator.update_angle(
            obj.orbital_angle,
            obj.angular_velocity,
            @tick_rate
          )

          obj.update(orbital_angle: new_angle)
        end
      end

      # Process ships that are traveling
      def process_traveling_ships(current_tick)
        traveling_ships = Models::PlayerShip.where(state: "traveling")

        traveling_ships.each do |ship|
          next unless ship.arrival_tick

          if current_tick >= ship.arrival_tick
            # Ship has arrived at destination
            arrive_ship(ship)
          else
            # Ship is still traveling - update position based on solution
            update_traveling_ship_position(ship, current_tick)
          end
        end
      end

      # Arrive a ship at its destination
      def arrive_ship(ship)
        @logger.info "Ship #{ship.id} arriving at destination #{ship.destination_id}"

        ship.update(
          current_location_id: ship.destination_id,
          destination_id: nil,
          arrival_tick: nil,
          state: "orbiting"
        )

        # TODO: Apply damage from journey
        # TODO: Deduct fuel consumption
      end

      # Update position of a traveling ship based on its trip solution
      def update_traveling_ship_position(ship, current_tick)
        # Find the trip solution for this ship
        solution = Models::TripSolution.first(player_ship_id: ship.id)
        return unless solution

        # Calculate how far along the journey we are
        # This is a simplified position update - in reality we'd interpolate
        # based on the acceleration profile

        # For now, just store that the ship is traveling
        # In Phase 3, we'll implement detailed position interpolation
        @logger.debug "Ship #{ship.id} traveling: tick #{current_tick}/#{ship.arrival_tick}"
      end
    end
  end
end
