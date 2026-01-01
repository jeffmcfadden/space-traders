# Development Tools

## Route Visualizer

Generates an SVG visualization of a simulated journey from Earth to Mars with randomized orbital positions.

### Usage

```bash
ruby dev/visualize_route.rb
```

### Output

Produces a 1000x1000px SVG file named `route_visualization_<timestamp>.svg` showing:

- **Orbital paths**: Earth's and Mars's orbits around the Sun
- **Planet positions**: Both at journey start (solid) and end (translucent)
- **Route waypoints**:
  - Start point (cyan)
  - Acceleration end point (yellow)
  - Coast end point (purple)
  - End point (cyan)
- **Journey statistics**: Distance, travel time, fuel required, max velocity, convergence info

### Example Output

The script generates a new random journey each time it runs, showing:
- Randomized starting positions for Earth and Mars
- Physics-based route calculation using the trajectory planner
- Iterative convergence to account for planetary motion during travel
- Visual representation of the acceleration-coast-deceleration flight profile

The visualization uses integer positions (kilometer precision) consistent with the database schema.
