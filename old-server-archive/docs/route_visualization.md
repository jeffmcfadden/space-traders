# Route Visualization Tool

## Overview

The route visualization tool (`dev/visualize_route.rb`) is a development utility that generates SVG visualizations of simulated space journeys from Earth to Mars. It demonstrates the physics engine's route calculation capabilities, including iterative convergence for moving target trajectories.

## How It Works

### 1. Setup Phase

The tool creates a minimal game world with:
- A star system (Sol) with the Sun at the origin
- Earth at 149.6 million km orbital radius with randomized angle
- Mars at 227.9 million km orbital radius with randomized angle
- A scout ship equipped with an ion drive engine

### 2. Route Calculation

Uses the physics engine's `TrajectoryPlanner.calculate_moving_target_trip` method:

```ruby
result = SpaceTraders::Physics::TrajectoryPlanner.calculate_moving_target_trip(
  player_ship: @player_ship,
  destination: @mars,
  current_tick: @game_state.current_tick,
  coast_distance: 0
)
```

**Iterative Convergence**: The planner iteratively "hones in" on the destination position by:
1. Calculating initial travel time to Mars's current position
2. Predicting where Mars will be after that travel time (accounting for orbital motion)
3. Recalculating travel time to the predicted position
4. Repeating until position difference is < 100 km (convergence)
5. Maximum 10 iterations

This accounts for the fact that planets move during the journey.

### 3. Visualization Generation

Creates a 1000x1000px SVG showing:

#### Orbital Elements
- **Orbit circles**: Faint gray circles showing Earth's and Mars's orbital paths
- **Sun**: Yellow circle at the center (origin point)

#### Planet Positions
- **Start positions** (solid): Where planets are at journey start
  - Earth: Blue circle with "Earth (start)" label
  - Mars: Orange circle with "Mars (start)" label
- **End positions** (translucent): Where planets will be when ship arrives
  - Earth: Faded blue circle with "Earth (end)" label
  - Mars: Faded orange circle with "Mars (end)" label

#### Route Visualization
The route is drawn as three connected line segments representing the three phases of flight:

1. **Acceleration Phase** (cyan, opacity 0.8)
   - From start position to acceleration end waypoint
   - Ship accelerates at maximum thrust

2. **Coast Phase** (cyan, opacity 0.6)
   - From acceleration end to coast end waypoint
   - Ship maintains constant velocity (no thrust)

3. **Deceleration Phase** (cyan, opacity 0.8)
   - From coast end to destination
   - Ship decelerates to arrive at zero velocity

#### Route Waypoints
- **Start** (cyan): Journey begins at Earth's position
- **Accel End** (yellow): Where acceleration ends
- **Coast End** (purple): Where deceleration begins
- **End** (cyan): Final destination at Mars's predicted position

#### Statistics Legend
A legend box in the lower-left shows:
- Total distance traveled (million km)
- Travel time (days)
- Fuel required (kg)
- Maximum velocity reached (km/s)
- Convergence status and iteration count

### 4. Technical Details

**Coordinate System**:
- Uses integer positions with kilometer precision
- Cartesian coordinates (x, y) in km from Sun at origin
- SVG viewport scales orbital distances to fit 1000x1000px canvas

**Color Scheme**:
- Background: Dark space blue (#000814)
- Sun: Yellow/gold (#ffd60a)
- Earth: Blue (#3a86ff)
- Mars: Orange/red (#fb5607)
- Route: Cyan (#06ffa5)
- Acceleration end: Yellow (#ffbe0b)
- Coast end: Purple (#8338ec)

## Usage

```bash
ruby dev/visualize_route.rb
```

Each run generates a new visualization with randomized starting positions:

```
Calculating route from Earth to Mars...
  Earth position: θ=357.88°
  Mars position: θ=282.33°
  Converged: true after 6 iterations
  Total ticks: 1363246
  Travel time: 15.78 days
  Distance: 220.19 million km
Generating SVG visualization...
Visualization saved to: route_visualization_1767135341.svg
```

## Sample Output

Below is an example visualization showing a journey where Earth and Mars are positioned approximately 90° apart in their orbits:

![Route Visualization Sample](route_visualization_sample.svg)

## Interpreting the Visualization

### Journey Phases

1. **Acceleration**: The ship applies maximum thrust, rapidly building velocity. This is visible as the first segment of the route (from start to yellow waypoint).

2. **Coast**: With no planets in a vacuum and no significant gravity, the ship coasts at constant velocity. In this simulation, coast distance is set to 0, so this phase may be very short or non-existent. This is the middle segment (yellow to purple waypoint).

3. **Deceleration**: The ship must slow down to arrive at Mars with zero relative velocity. This is the final segment (purple waypoint to end).

### Position Accuracy

The visualization demonstrates the physics engine's ability to:
- Calculate exact positions at any point in time
- Account for orbital motion during long journeys
- Use integer arithmetic (km precision) without loss of accuracy
- Converge on moving target trajectories within a few iterations

### Scale Considerations

- Inner orbits (Earth, Mars) fit comfortably in the viewport
- For outer planet journeys (Jupiter, Saturn), the scale would adjust automatically
- The Sun is drawn larger than scale for visibility
- Waypoint markers are exaggerated for clarity

## Use Cases

This visualization tool is useful for:

- **Development**: Verifying physics calculations are correct
- **Debugging**: Visual inspection of route geometry
- **Documentation**: Demonstrating how the game's travel system works
- **Testing**: Comparing different journey scenarios
- **Analysis**: Understanding fuel costs and travel times for various planetary positions

## Future Enhancements

Potential improvements to the visualization:
- Animate the journey over time
- Show velocity profile graph
- Display multiple route options (different coast distances)
- Visualize gravitational influences
- Add waypoint time annotations
- Support for more complex multi-leg journeys
- Integration with actual game state (not just random scenarios)
