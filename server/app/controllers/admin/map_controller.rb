module Admin
  class MapController < BaseController
    def show
      @game_state = GameState.instance
      @star_system = StarSystem.find_by(name: "Sol")

      if @star_system
        @celestial_objects = @star_system.celestial_objects.includes(:parent)

        # Get all positions
        @objects_with_positions = @celestial_objects.map do |obj|
          position = obj.absolute_position.point
          {
            object: obj,
            x: position.x,
            y: position.y
          }
        end

        # Focus on inner planets - scale to show up to Mars orbit (about 228 million km)
        # Use 250 million km as max distance to give a bit of margin beyond Mars
        max_distance = 250_000_000.0  # 250 million km
        # Leave some margin (use 90% of available space)
        @scale = 450.0 / max_distance

        # Get all player ships and their positions
        @ships_with_positions = PlayerShip.all.map do |ship|
          position = if ship.traveling?
            # Get current position along route
            CelestialNavigator.current_position(ship, @game_state.current_time)
          else
            # Get position at current location
            ship.current_location.absolute_position
          end

          if position
            point = position.point
            {
              ship: ship,
              x: point.x,
              y: point.y
            }
          else
            nil
          end
        end.compact
      end
    end
  end
end
