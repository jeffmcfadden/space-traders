require "sinatra/base"
require "oj"
require "logger"

module SpaceTraders
  module Processes
    # APIServer process - handles incoming API requests
    class APIServer < Sinatra::Base
      # Set Oj to use compat mode for consistent JSON keys
      Oj.default_options = { mode: :compat }

      configure do
        set :logging, true
        set :dump_errors, false
        set :raise_errors, false
        set :show_exceptions, false
      end

      # Health check endpoint
      get "/health" do
        content_type :json
        Oj.dump({ status: "ok", timestamp: Time.now.to_i })
      end

      # Get game state
      get "/game/state" do
        content_type :json

        game_state = Models::GameState.instance
        if game_state
          Oj.dump({
            current_tick: game_state.current_tick,
            status: game_state.status,
            updated_at: game_state.updated_at
          })
        else
          status 404
          Oj.dump({ error: "Game state not initialized" })
        end
      end

      # Request a trip calculation
      post "/trips/calculate" do
        content_type :json

        begin
          params = Oj.load(request.body.read)
          player_ship_id = params["player_ship_id"]
          destination_id = params["destination_id"]
          coast_distance = (params["coast_distance"] || 0.0).round

          # Validate inputs
          unless player_ship_id && destination_id
            status 400
            return Oj.dump({ error: "player_ship_id and destination_id required" })
          end

          # Create trip calculation request
          trip_calc = Models::TripCalculation.create(
            player_ship_id: player_ship_id,
            destination_id: destination_id,
            coast_distance: coast_distance,
            status: "pending"
          )

          status 201
          Oj.dump({
            id: trip_calc.id,
            status: trip_calc.status,
            created_at: trip_calc.created_at
          })
        rescue Oj::ParseError
          status 400
          Oj.dump({ error: "Invalid JSON" })
        rescue Sequel::ValidationFailed => e
          status 422
          Oj.dump({ error: "Validation failed: #{e.message}" })
        rescue => e
          settings.logger.error "Error creating trip calculation: #{e.message}"
          status 500
          Oj.dump({ error: "Internal server error" })
        end
      end

      # Submit a trip solution (from TripCalculator)
      post "/trips/:id/solution" do
        content_type :json

        begin
          trip_calc_id = params[:id].to_i
          solution_params = Oj.load(request.body.read)

          trip_calc = Models::TripCalculation[trip_calc_id]
          unless trip_calc
            status 404
            return Oj.dump({ error: "Trip calculation not found" })
          end

          # Create solution (convert position/distance to integers)
          solution = Models::TripSolution.create(
            trip_calculation_id: trip_calc_id,
            player_ship_id: solution_params["player_ship_id"],
            total_distance: solution_params["total_distance"].round,
            total_ticks: solution_params["total_ticks"],
            fuel_required: solution_params["fuel_required"],
            start_x: solution_params["start_x"].round,
            start_y: solution_params["start_y"].round,
            end_x: solution_params["end_x"].round,
            end_y: solution_params["end_y"].round,
            acceleration: solution_params["acceleration"],
            max_velocity: solution_params["max_velocity"],
            acceleration_distance: solution_params["acceleration_distance"].round,
            acceleration_time: solution_params["acceleration_time"],
            coast_distance: solution_params["coast_distance"].round,
            coast_time: solution_params["coast_time"],
            deceleration_distance: solution_params["deceleration_distance"].round,
            deceleration_time: solution_params["deceleration_time"]
          )

          # Mark calculation as completed
          trip_calc.mark_completed!

          status 201
          Oj.dump({
            id: solution.id,
            trip_calculation_id: trip_calc_id,
            total_ticks: solution.total_ticks,
            created_at: solution.created_at
          })
        rescue Oj::ParseError
          status 400
          Oj.dump({ error: "Invalid JSON" })
        rescue Sequel::ValidationFailed => e
          status 422
          Oj.dump({ error: "Validation failed: #{e.message}" })
        rescue => e
          settings.logger.error "Error creating trip solution: #{e.message}"
          status 500
          Oj.dump({ error: "Internal server error" })
        end
      end

      # Get trip calculation status
      get "/trips/:id" do
        content_type :json

        trip_calc = Models::TripCalculation[params[:id].to_i]
        unless trip_calc
          status 404
          return Oj.dump({ error: "Trip calculation not found" })
        end

        result = {
          id: trip_calc.id,
          player_ship_id: trip_calc.player_ship_id,
          destination_id: trip_calc.destination_id,
          status: trip_calc.status,
          coast_distance: trip_calc.coast_distance,
          created_at: trip_calc.created_at
        }

        # Include solution if completed
        if trip_calc.completed? && trip_calc.trip_solution
          solution = trip_calc.trip_solution
          result[:solution] = {
            total_distance: solution.total_distance,
            total_ticks: solution.total_ticks,
            fuel_required: solution.fuel_required
          }
        end

        # Include error if failed
        if trip_calc.failed?
          result[:error_message] = trip_calc.error_message
        end

        Oj.dump(result)
      end

      # Error handlers
      error 404 do
        content_type :json
        Oj.dump({ error: "Not found" })
      end

      error do
        content_type :json
        status 500
        Oj.dump({ error: "Internal server error" })
      end

      # Class method to run the server in a separate process
      def self.run_in_process!(port: 4567, logger: nil)
        set :port, port
        set :bind, "0.0.0.0"
        set :logger, logger || Logger.new($stdout)
        set :quiet, true

        logger = settings.logger
        logger.info "APIServer starting on port #{port}"

        run!
      end
    end
  end
end
