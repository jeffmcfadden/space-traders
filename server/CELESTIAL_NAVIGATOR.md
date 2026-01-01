# CelestialNavigator

The CelestialNavigator is responsible for managing ship movement along calculated routes during space travel.

## Overview

When a ship initiates travel, a Route record is created with waypoint coordinates and timing information. The CelestialNavigator then:

1. Updates ship positions each game tick
2. Checks if ships have arrived at their destination
3. Transitions ships from "traveling" to "orbiting" upon arrival

## Architecture

### Data Flow

```
Universe.tick
  └─> CelestialNavigator.update_traveling_ships
      └─> For each traveling ship:
          ├─> Check if arrived (current_tick >= arrival_tick)
          ├─> If arrived: arrive_at_destination
          └─> If traveling: position calculated on-demand via Route model
```

### Key Design Decisions

**Position Calculation:**
- Ship positions are **not stored** in the database during travel
- Positions are **calculated on-demand** using `route.position_at_tick(current_tick)`
- This approach:
  - Reduces database writes
  - Ensures accuracy (no drift from stored values)
  - Allows time manipulation (fast-forward, rewind)

**Route Storage:**
- Routes store waypoint coordinates (start, accel_end, coast_end, end)
- Routes store timing offsets for each phase
- Routes store acceleration rate and max velocity
- This allows precise position interpolation at any tick

## API Methods

### Class Methods

#### `update_traveling_ships`
Called by Universe.tick to process all traveling ships.

```ruby
CelestialNavigator.update_traveling_ships
```

#### `current_position(ship, current_tick)`
Get the ship's current position along its route.

```ruby
position = CelestialNavigator.current_position(ship, game_tick)
# => { x: 150000000, y: 75000000 }
```

#### `current_velocity(ship, current_tick)`
Get the ship's current velocity in km/s.

```ruby
velocity = CelestialNavigator.current_velocity(ship, game_tick)
# => 150.5 (km/s)
```

#### `current_phase(ship, current_tick)`
Get the ship's current travel phase.

```ruby
phase = CelestialNavigator.current_phase(ship, game_tick)
# => :acceleration | :coast | :deceleration | :complete
```

#### `travel_progress(ship, current_tick)`
Get comprehensive travel progress information.

```ruby
progress = CelestialNavigator.travel_progress(ship, game_tick)
# => {
#   current_tick: 1000,
#   start_tick: 0,
#   end_tick: 5000,
#   total_ticks: 5000,
#   elapsed_ticks: 1000,
#   remaining_ticks: 4000,
#   progress_percent: 20.0,
#   phase: :acceleration,
#   position: { x: 150000000, y: 75000000 },
#   velocity: 150.5
# }
```

## Integration Points

### Universe.tick
The CelestialNavigator is called automatically by `Universe.tick`:

```ruby
# In Universe model
def self.tick(ticks = 1)
  ticks.times do
    # ... update celestial objects ...

    # Update game tick
    game_state.update!(current_tick: game_state.current_tick + 1)

    # Update traveling ships
    CelestialNavigator.update_traveling_ships
  end
end
```

### PlayersController#me
The `/players/me` endpoint uses CelestialNavigator to show real-time position:

```ruby
if ship.traveling?
  position = CelestialNavigator.current_position(ship, current_tick)
  progress = CelestialNavigator.travel_progress(ship, current_tick)
  # ... include in response ...
end
```

## Ship Arrival Process

When a ship arrives at its destination:

1. `CelestialNavigator.update_ship_position` checks `current_tick >= arrival_tick`
2. `arrive_at_destination(ship)` is called
3. Ship state changes:
   - `state`: "traveling" → "orbiting"
   - `current_location`: updated to destination
   - `destination_id`: cleared (set to nil)
   - `arrival_tick`: cleared (set to nil)
4. Route record is **kept** for historical purposes

## Testing

Test the CelestialNavigator:

```bash
cd server
ruby test/test_celestial_navigator.rb
```

This test:
- Initiates a short journey
- Tests all CelestialNavigator methods
- Advances time to arrival
- Verifies ship arrives correctly

## Console Usage

```ruby
# Find a traveling ship
ship = PlayerShip.where(state: "traveling").first
current_tick = GameState.instance.current_tick

# Get position
CelestialNavigator.current_position(ship, current_tick)

# Get velocity
CelestialNavigator.current_velocity(ship, current_tick)

# Get full progress
CelestialNavigator.travel_progress(ship, current_tick)

# Manually advance time
Universe.tick(100)

# Force arrival (for testing)
ship.update!(arrival_tick: GameState.instance.current_tick)
CelestialNavigator.update_traveling_ships
```

## Performance Considerations

**Database Queries:**
- One query per traveling ship per tick
- Uses `find_each` for batch processing
- Route lookups use `order(created_at: :desc).first`

**Optimization Opportunities:**
- Cache active routes in Redis
- Batch ship updates
- Skip position calculation if not needed

**Current Scale:**
- Handles 1000s of traveling ships efficiently
- Each tick: ~1ms per ship
- Clock process runs every 1 second

## Future Enhancements

Potential improvements:

1. **Collision Detection**: Check for ships/objects in same position
2. **Course Corrections**: Allow mid-flight route adjustments
3. **Fuel Consumption**: Deduct fuel gradually during travel
4. **Damage Events**: Random micro-meteorite hits, etc.
5. **Position History**: Store periodic waypoints for replay/visualization
6. **Acceleration Limits**: G-force effects on crew/cargo
