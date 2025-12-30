require_relative "constants"

module SpaceTraders
  module Physics
    # Calculator for travel damage based on distance and armor
    class DamageCalculator
      include Constants

      # Result object for damage calculations
      DamageReport = Struct.new(
        :total_damage,         # Total raw damage from travel
        :mitigated_damage,     # Damage after armor mitigation
        :hull_damage,          # Damage applied to hull
        :armor_damage,         # Total damage absorbed by armor
        :armor_breakdown       # Hash of armor_id => damage dealt
      )

      # Calculate damage from a journey
      # @param distance [Float] Travel distance in km
      # @param armors [Array<Hash>] Array of { id: Integer, defense: Float, current_health: Float, max_health: Float }
      # @param current_hull_health [Float] Current hull health
      # @return [DamageReport] Damage report
      def self.calculate_damage(distance:, armors:, current_hull_health:)
        # Calculate base damage from distance
        total_damage = base_damage_for_distance(distance)

        # Calculate damage mitigation from armor
        total_defense = armors.sum { |a| a[:defense] }
        mitigation_multiplier = calculate_mitigation(total_defense)

        mitigated_damage = total_damage * mitigation_multiplier

        # Distribute damage across armor and hull
        armor_breakdown = {}
        remaining_damage = mitigated_damage

        # Sort armor by current health (damage weakest first)
        sorted_armors = armors.sort_by { |a| a[:current_health] }

        sorted_armors.each do |armor|
          break if remaining_damage <= 0

          # Calculate how much damage this armor can absorb
          absorbable = armor[:current_health]
          absorbed = [remaining_damage, absorbable].min

          armor_breakdown[armor[:id]] = absorbed
          remaining_damage -= absorbed
        end

        total_armor_damage = armor_breakdown.values.sum
        hull_damage = remaining_damage # Whatever's left goes to hull

        DamageReport.new(
          total_damage,
          mitigated_damage,
          hull_damage,
          total_armor_damage,
          armor_breakdown
        )
      end

      # Calculate base damage for a given distance
      # @param distance [Float] Distance in km
      # @return [Float] Base damage points
      def self.base_damage_for_distance(distance)
        (distance / MILLION_KM) * BASE_DAMAGE_RATE_PER_MILLION_KM
      end

      # Calculate damage mitigation multiplier from armor defense
      # @param total_defense [Float] Sum of all armor defense ratings
      # @return [Float] Mitigation multiplier (0.0 to 1.0)
      def self.calculate_mitigation(total_defense)
        # Formula: 1 / (1 + defense/100)
        # This means:
        # - 0 defense = 1.0 multiplier (no mitigation)
        # - 100 defense = 0.5 multiplier (50% mitigation)
        # - 400 defense = 0.2 multiplier (80% mitigation)
        1.0 / (1.0 + total_defense / 100.0)
      end

      # Apply damage report to a player ship
      # Updates armor health and hull health
      # @param player_ship [PlayerShip] The ship to damage
      # @param damage_report [DamageReport] The damage to apply
      # @return [Hash] Results { hull_destroyed: Boolean, armors_destroyed: Array<Integer> }
      def self.apply_damage(player_ship, damage_report)
        armors_destroyed = []

        # Apply armor damage
        damage_report.armor_breakdown.each do |armor_id, damage|
          equipment = player_ship.equipment_dataset
            .where(equipment_type: "Armor", equipment_id: armor_id)
            .first

          next unless equipment

          # For now, we track armor damage conceptually
          # In a full implementation, we'd need an armor_health column
          # This is a placeholder for future implementation
          if damage >= equipment.equipment.max_health
            armors_destroyed << armor_id
          end
        end

        # Apply hull damage
        new_hull_health = player_ship.hull_health - damage_report.hull_damage
        hull_destroyed = new_hull_health <= 0

        # Update ship (in a real scenario, this would be in a service/transaction)
        player_ship.update(hull_health: [new_hull_health, 0].max) unless hull_destroyed

        {
          hull_destroyed: hull_destroyed,
          armors_destroyed: armors_destroyed,
          final_hull_health: hull_destroyed ? 0 : new_hull_health
        }
      end

      # Calculate if a journey would be fatal
      # @param distance [Float] Travel distance in km
      # @param armors [Array<Hash>] Array of armor data
      # @param current_hull_health [Float] Current hull health
      # @return [Boolean] True if journey would destroy the ship
      def self.fatal_journey?(distance:, armors:, current_hull_health:)
        damage_report = calculate_damage(
          distance: distance,
          armors: armors,
          current_hull_health: current_hull_health
        )

        total_protection = armors.sum { |a| a[:current_health] } + current_hull_health
        mitigated_damage = damage_report.mitigated_damage

        mitigated_damage >= total_protection
      end
    end
  end
end
