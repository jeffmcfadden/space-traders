require "logger"
require "net/http"
require "uri"

module SpaceTraders
  module Processes
    # TripCalculationServer process - manages trip route calculations
    # Runs independently to avoid blocking the main loop with intensive calculations
    # Delegates actual calculation work to Physics::TrajectoryPlanner
    class TripCalculationServer
      attr_reader :logger, :running, :check_rate, :api_port

      def initialize(check_rate: 0.5, api_port: 4567, logger: nil)
        @check_rate = check_rate  # seconds between checks (0.5 = 2Hz)
        @api_port = api_port
        @logger = logger || Logger.new($stdout)
        @running = false
      end

      # Start the calculator loop
      def start
        @logger.info "TripCalculationServer starting with check rate: #{@check_rate}s (#{1.0/@check_rate}Hz)"
        @running = true

        while @running
          check_start = Time.now

          begin
            process_pending_calculations
          rescue => e
            @logger.error "Error processing calculations: #{e.message}"
            @logger.error e.backtrace.join("\n")
          end

          # Sleep for remaining check time
          elapsed = Time.now - check_start
          sleep_time = @check_rate - elapsed
          sleep(sleep_time) if sleep_time > 0
        end

        @logger.info "TripCalculationServer stopped"
      end

      # Stop the calculator gracefully
      def stop
        @logger.info "TripCalculationServer stopping..."
        @running = false
      end

      # Check if running
      def running?
        @running
      end

      private

      # Process pending trip calculations
      def process_pending_calculations
        pending = Models::TripCalculation.where(status: "pending").all

        if pending.any?
          @logger.debug "Found #{pending.count} pending calculations"
        end

        pending.each do |trip_calc|
          begin
            calculate_trip(trip_calc)
          rescue => e
            @logger.error "Error calculating trip #{trip_calc.id}: #{e.message}"
            trip_calc.mark_failed!(e.message)
          end
        end
      end

      # Calculate a trip route using physics module
      def calculate_trip(trip_calc)
        @logger.info "Calculating trip #{trip_calc.id} for ship #{trip_calc.player_ship_id}"

        trip_calc.mark_calculating!

        # Get ship and destination
        ship = trip_calc.player_ship
        destination = trip_calc.destination

        # Get current game state for tick calculations
        game_state = Models::GameState.instance
        current_tick = game_state.current_tick

        # Delegate to physics module for calculation
        result = Physics::TrajectoryPlanner.calculate_moving_target_trip(
          player_ship: ship,
          destination: destination,
          current_tick: current_tick,
          coast_distance: trip_calc.coast_distance
        )

        # Log convergence info
        if result.converged
          @logger.info "Trip #{trip_calc.id} converged after #{result.iterations} iterations"
        else
          @logger.warn "Trip #{trip_calc.id} did not converge (#{result.iterations} iterations), using best estimate"
        end

        # Submit solution to API
        submit_solution(
          trip_calc_id: trip_calc.id,
          player_ship_id: ship.id,
          result: result
        )

        @logger.info "Trip #{trip_calc.id} calculated: #{result.travel_plan.total_time.round(1)}s (#{result.total_ticks} ticks)"
      end

      # Submit calculated solution to API server
      def submit_solution(trip_calc_id:, player_ship_id:, result:)
        uri = URI("http://localhost:#{@api_port}/trips/#{trip_calc_id}/solution")

        solution_data = {
          player_ship_id: player_ship_id,
          total_distance: result.travel_plan.acceleration_distance + result.travel_plan.coast_distance + result.travel_plan.deceleration_distance,
          total_ticks: result.total_ticks,
          fuel_required: result.travel_plan.fuel_required,
          start_x: result.start_position[:x],
          start_y: result.start_position[:y],
          end_x: result.end_position[:x],
          end_y: result.end_position[:y],
          acceleration: result.travel_plan.max_velocity / result.travel_plan.acceleration_time,  # a = v/t
          max_velocity: result.travel_plan.max_velocity,
          acceleration_distance: result.travel_plan.acceleration_distance,
          acceleration_time: result.travel_plan.acceleration_time,
          coast_distance: result.travel_plan.coast_distance,
          coast_time: result.travel_plan.coast_time,
          deceleration_distance: result.travel_plan.deceleration_distance,
          deceleration_time: result.travel_plan.deceleration_time
        }

        http = Net::HTTP.new(uri.host, uri.port)
        request = Net::HTTP::Post.new(uri.path, { "Content-Type" => "application/json" })
        request.body = Oj.dump(solution_data)

        response = http.request(request)

        unless response.is_a?(Net::HTTPSuccess)
          raise "Failed to submit solution: #{response.code} #{response.body}"
        end

        @logger.debug "Solution submitted successfully"
      end
    end
  end
end
