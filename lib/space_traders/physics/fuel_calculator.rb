require_relative "constants"

module SpaceTraders
  module Physics
    # Calculator for fuel consumption using matter-to-energy conversion
    # Based on E = mc² with engine efficiency ratings
    class FuelCalculator
      include Constants

      # Calculate fuel required for a given energy expenditure
      # @param energy_required [Float] Energy in Joules
      # @param engine_efficiency [Float] Engine efficiency rating (0.0 to 1.0)
      # @return [Float] Fuel mass in kg
      def self.fuel_for_energy(energy_required, engine_efficiency)
        raise ArgumentError, "Engine efficiency must be between 0 and 1" if engine_efficiency <= 0 || engine_efficiency > 1

        # E = mc² * efficiency
        # m = E / (c² * efficiency)
        energy_required / (FUEL_ENERGY_PER_KG * engine_efficiency)
      end

      # Calculate energy available from a given fuel mass
      # @param fuel_mass [Float] Fuel mass in kg
      # @param engine_efficiency [Float] Engine efficiency rating (0.0 to 1.0)
      # @return [Float] Available energy in Joules
      def self.energy_from_fuel(fuel_mass, engine_efficiency)
        raise ArgumentError, "Engine efficiency must be between 0 and 1" if engine_efficiency <= 0 || engine_efficiency > 1

        fuel_mass * FUEL_ENERGY_PER_KG * engine_efficiency
      end

      # Calculate fuel consumption for a force applied over a distance
      # @param force [Float] Force in Newtons
      # @param distance [Float] Distance in km
      # @param engine_efficiency [Float] Engine efficiency rating (0.0 to 1.0)
      # @return [Float] Fuel mass in kg
      def self.fuel_for_thrust(force, distance, engine_efficiency)
        # Work = Force × Distance
        # Convert distance from km to m
        distance_m = distance * KM_TO_M
        energy_required = force * distance_m

        fuel_for_energy(energy_required, engine_efficiency)
      end

      # Calculate combined engine efficiency from multiple engines
      # Uses weighted average based on thrust output
      # @param engines [Array<Hash>] Array of { thrust: Float, efficiency: Float }
      # @return [Float] Combined efficiency (0.0 to 1.0)
      def self.combined_efficiency(engines)
        return 0.0 if engines.empty?

        total_thrust = engines.sum { |e| e[:thrust] }
        return 0.0 if total_thrust == 0

        weighted_efficiency = engines.sum { |e| e[:thrust] * e[:efficiency] }
        weighted_efficiency / total_thrust
      end

      # Calculate total thrust from multiple engines
      # @param engines [Array<Hash>] Array of { thrust: Float }
      # @return [Float] Total thrust in Newtons
      def self.total_thrust(engines)
        engines.sum { |e| e[:thrust] }
      end
    end
  end
end
