class StarSystemsController < ApplicationController
  # GET /star_systems/:name
  def show
    star_system = StarSystem.find_by(name: params[:name])

    unless star_system
      render json: { error: "Star system not found: #{params[:name]}" }, status: :not_found
      return
    end

    # Get all celestial objects in this system
    celestial_objects = star_system.celestial_objects.map do |obj|
      {
        id: obj.id,
        name: obj.name,
        type: obj.celestial_type,
        parent_id: obj.parent_id,
        parent_name: obj.parent&.name,
        orbital_radius: obj.orbital_radius,
        orbital_angle: obj.orbital_angle,
        angular_velocity: obj.angular_velocity,
        radius: obj.radius,
        mass: obj.mass,
        position: obj.absolute_position.point.to_h  # Convert Position to Cartesian coordinates
      }
    end

    # Group by type for easier navigation
    grouped = celestial_objects.group_by { |obj| obj[:type] }

    render json: {
      star_system: {
        id: star_system.id,
        name: star_system.name,
        description: star_system.description
      },
      celestial_objects: celestial_objects,
      summary: {
        total: celestial_objects.count,
        by_type: grouped.transform_values(&:count)
      }
    }
  end
end
