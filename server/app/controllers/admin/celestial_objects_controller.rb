module Admin
  class CelestialObjectsController < BaseController
    def index
      @celestial_objects = CelestialObject.includes(:star_system, :parent).order(:star_system_id, :parent_id, :name)
      @game_state = GameState.instance
    end
  end
end
