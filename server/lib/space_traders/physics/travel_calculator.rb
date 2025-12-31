require_relative "constants"
require_relative "fuel_calculator"

module SpaceTraders
  module Physics
    # Calculator for ship travel with constant acceleration profiles
    # Handles: accelerate → coast → decelerate
    class TravelCalculator
      include Constants

      # Result object for travel calculations
      TravelPlan = Struct.new(
        :total_time,           # Total travel time in seconds
        :fuel_required,        # Fuel mass required in kg
        :acceleration_time,    # Time spent accelerating (seconds)
        :coast_time,           # Time spent coasting (seconds)
        :deceleration_time,    # Time spent decelerating (seconds)
        :max_velocity,         # Maximum velocity reached (m/s)
        :acceleration_distance,# Distance during acceleration (km)
        :coast_distance,       # Distance during coast (km)
        :deceleration_distance # Distance during deceleration (km)
      )

      # Calculate travel plan for a journey
      # @param distance [Float] Travel distance in km
      # @param ship_mass [Float] Total ship mass in kg (base + equipment + cargo + fuel)
      # @param total_thrust [Float] Total engine thrust in Newtons
      # @param max_acceleration [Float] Ship's maximum acceleration in m/s²
      # @param engine_efficiency [Float] Combined engine efficiency (0.0 to 1.0)
      # @param coast_distance [Float] Optional coast distance in km (default: 0)
      # @return [TravelPlan] Complete travel plan
      def self.calculate_travel(distance:, ship_mass:, total_thrust:, max_acceleration:, engine_efficiency:, coast_distance: 0.0)
        raise ArgumentError, "Distance must be positive" if distance <= 0
        raise ArgumentError, "Ship mass must be positive" if ship_mass <= 0
        raise ArgumentError, "Total thrust must be positive" if total_thrust <= 0
        raise ArgumentError, "Max acceleration must be positive" if max_acceleration <= 0
        raise ArgumentError, "Coast distance cannot be negative" if coast_distance < 0
        raise ArgumentError, "Coast distance cannot exceed total distance" if coast_distance >= distance

        # Calculate actual acceleration (limited by both thrust and ship's max)
        thrust_acceleration = total_thrust / ship_mass
        acceleration = [thrust_acceleration, max_acceleration].min

        # Convert distance to meters for calculations
        distance_m = distance * KM_TO_M
        coast_distance_m = coast_distance * KM_TO_M

        if coast_distance > 0
          # With coast phase: accelerate → coast → decelerate
          calculate_with_coast(distance_m, coast_distance_m, acceleration, total_thrust, engine_efficiency)
        else
          # No coast: accelerate → decelerate (symmetric)
          calculate_without_coast(distance_m, acceleration, total_thrust, engine_efficiency)
        end
      end

      private

      # Calculate travel plan without coast phase (symmetric acceleration/deceleration)
      def self.calculate_without_coast(distance_m, acceleration, total_thrust, engine_efficiency)
        # For symmetric profile: d = 2 * (0.5 * a * t²) = a * t²
        # So t = sqrt(d / a)
        accel_time = Math.sqrt(distance_m / acceleration)
        decel_time = accel_time  # Symmetric

        # Maximum velocity at midpoint
        max_velocity = acceleration * accel_time

        # Distance for each phase (should be half each)
        accel_distance_m = 0.5 * acceleration * (accel_time ** 2)
        decel_distance_m = accel_distance_m

        # Total time
        total_time = accel_time + decel_time

        # Fuel calculation: F × d / efficiency
        # We apply thrust during both acceleration and deceleration
        total_thrust_distance_m = accel_distance_m + decel_distance_m
        fuel_required = FuelCalculator.fuel_for_thrust(
          total_thrust,
          total_thrust_distance_m * M_TO_KM,
          engine_efficiency
        )

        TravelPlan.new(
          total_time,
          fuel_required,
          accel_time,
          0.0,  # No coast time
          decel_time,
          max_velocity,
          accel_distance_m * M_TO_KM,
          0.0,  # No coast distance
          decel_distance_m * M_TO_KM
        )
      end

      # Calculate travel plan with coast phase
      def self.calculate_with_coast(distance_m, coast_distance_m, acceleration, total_thrust, engine_efficiency)
        # Remaining distance after coast
        accel_decel_distance_m = distance_m - coast_distance_m

        # For symmetric accel/decel: each phase covers half of accel_decel_distance
        accel_distance_m = accel_decel_distance_m / 2.0
        decel_distance_m = accel_distance_m

        # Calculate time for acceleration phase
        # d = 0.5 * a * t²
        # t = sqrt(2d / a)
        accel_time = Math.sqrt(2.0 * accel_distance_m / acceleration)
        decel_time = accel_time  # Symmetric

        # Maximum velocity reached at end of acceleration
        max_velocity = acceleration * accel_time

        # Coast time: d = v * t, so t = d / v
        coast_time = coast_distance_m / max_velocity

        # Total time
        total_time = accel_time + coast_time + decel_time

        # Fuel calculation: only during thrust phases (accel + decel)
        total_thrust_distance_m = accel_distance_m + decel_distance_m
        fuel_required = FuelCalculator.fuel_for_thrust(
          total_thrust,
          total_thrust_distance_m * M_TO_KM,
          engine_efficiency
        )

        TravelPlan.new(
          total_time,
          fuel_required,
          accel_time,
          coast_time,
          decel_time,
          max_velocity,
          accel_distance_m * M_TO_KM,
          coast_distance_m * M_TO_KM,
          decel_distance_m * M_TO_KM
        )
      end

      public

      # Calculate the tick when a ship will arrive
      # @param current_tick [Integer] Current game tick
      # @param travel_time [Float] Travel time in seconds
      # @param tick_duration [Float] Duration of one tick in seconds
      # @return [Integer] Arrival tick
      def self.arrival_tick(current_tick, travel_time, tick_duration = DEFAULT_TICK_DURATION)
        ticks_to_travel = (travel_time / tick_duration).ceil
        current_tick + ticks_to_travel
      end

      # Calculate total ship mass including all components
      # @param ship [Ship] Ship model with base_mass
      # @param equipment_mass [Float] Total mass of all equipment in kg
      # @param cargo_mass [Float] Total mass of cargo in kg
      # @param fuel_mass [Float] Current fuel mass in kg
      # @return [Float] Total mass in kg
      def self.total_ship_mass(ship, equipment_mass, cargo_mass, fuel_mass)
        ship.base_mass + equipment_mass + cargo_mass + fuel_mass
      end
    end
  end
end
