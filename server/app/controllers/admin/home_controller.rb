module Admin
  class HomeController < BaseController
    def index
      @game_state = GameState.instance
      @player_count = Player.count
      @ship_count = PlayerShip.count
      @traveling_ships = PlayerShip.where(state: "traveling").count
      @star_system_count = StarSystem.count
      @celestial_object_count = CelestialObject.count
    end
  end
end
