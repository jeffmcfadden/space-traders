# Space Traders API

## Universe Setup

Before creating players, you should set up the universe with celestial objects.

### Reset Universe

**From Rails console:**
```ruby
Universe.reset!
```

**From command line:**
```bash
bundle exec rake universe:reset
```

**What Gets Created:**

The Sol system with:
- **Sun** (star at origin)
- **8 Planets:**
  - Mercury
  - Venus
  - Earth (with Moon)
  - Mars (with Phobos and Deimos)
  - Jupiter (with Io, Europa, Ganymede, Callisto)
  - Saturn (with Titan)
  - Uranus
  - Neptune (with Triton)
- **Total: 12 moons**

All celestial objects include:
- Realistic orbital radii (in km)
- Randomized starting orbital angles
- Accurate angular velocities based on real orbital periods
- Physical properties (radius, mass)

### View Universe Summary

```bash
bundle exec rake universe:summary
```

This displays all star systems with their celestial objects grouped by type.

### Advance Time (Tick)

**Automatic (Recommended for Development):**

Run the clock process in a separate terminal to automatically advance time every second:
```bash
bin/clock
```

This runs in the background and updates:
- All celestial object orbital positions
- Game state tick counter
- Traveling ship positions (checks for arrivals)

All in real-time.

**Manual (For Testing):**

From Rails console:
```ruby
# Advance by 1 tick
Universe.tick

# Advance by multiple ticks
Universe.tick(100)
```

From command line:
```bash
# Advance by 1 tick
bundle exec rake universe:tick

# Advance by 100 ticks
bundle exec rake universe:tick[100]
```

This updates the orbital positions of all celestial objects based on their angular velocities. Each tick advances time by the game's tick rate (default: 1 second per tick).

## Star Systems

### Get Star System

**Endpoint:** `GET /star_systems/:name`

Returns detailed information about a star system and all its celestial objects.

**Parameters:**
- `name` (path): The star system name (e.g., "Sol")

**Response:**
```json
{
  "star_system": {
    "id": 1,
    "name": "Sol",
    "description": "The Solar System - home to Earth and humanity"
  },
  "celestial_objects": [
    {
      "id": 1,
      "name": "Sun",
      "type": "star",
      "parent_id": null,
      "parent_name": null,
      "orbital_radius": 0,
      "orbital_angle": 0,
      "angular_velocity": 0,
      "radius": 696000,
      "mass": 1.989e30,
      "position": { "x": 0, "y": 0 }
    },
    {
      "id": 2,
      "name": "Earth",
      "type": "planet",
      "parent_id": 1,
      "parent_name": "Sun",
      "orbital_radius": 149600000,
      "orbital_angle": 3.14159,
      "angular_velocity": 1.991e-7,
      "radius": 6371,
      "mass": 5.972e24,
      "position": { "x": -149600000, "y": 0 }
    }
  ],
  "summary": {
    "total": 21,
    "by_type": {
      "star": 1,
      "planet": 8,
      "moon": 12
    }
  }
}
```

**Example Usage:**
```bash
curl http://localhost:3000/star_systems/Sol
```

**Notes:**
- Each celestial object includes its current `position` calculated from its orbital parameters
- Objects are returned in the order they were created
- The `parent_id` and `parent_name` fields indicate which object this one orbits
- The `summary` provides a quick count of objects by type

## Player Management

### Get Current Player

**Endpoint:** `GET /players/me`

Returns the current player's data, including their main ship, location, and game state.

**Response:**
```json
{
  "player": {
    "id": 1,
    "username": "jeff",
    "credits": 10000
  },
  "ship": {
    "id": 1,
    "name": "jeff's Ship",
    "state": "orbiting",
    "hull_health": 100.0,
    "fuel": 1000.0,
    "location": {
      "id": 22,
      "name": "Earth",
      "type": "planet",
      "star_system": "Sol"
    },
    "position": {
      "x": -103288848,
      "y": -108220025
    },
    "equipment": {
      "engines": [
        {
          "id": 1,
          "name": "Basic Ion Drive",
          "thrust": 100000.0
        }
      ],
      "total_thrust": 100000.0
    },
    "cargo": {
      "mass": 0.0,
      "volume": 0.0,
      "capacity_mass": 5000.0,
      "capacity_volume": 50.0
    },
    "total_mass": 11000.0
  },
  "game_state": {
    "current_tick": 1234,
    "tick_rate": 1.0,
    "status": "running"
  }
}
```

**When traveling, additional fields are included:**
```json
{
  "ship": {
    ...
    "destination": {
      "id": 24,
      "name": "Mars",
      "type": "planet",
      "arrival_tick": 5000
    },
    "route": {
      "current_tick": 1234,
      "end_tick": 5000,
      "ticks_remaining": 3766,
      "phase": "acceleration"
    }
  }
}
```

**Example Usage:**
```bash
curl http://localhost:3000/players/me
```

**Notes:**
- Uses the player set in `Current.player` (configured in ApplicationController)
- Position is calculated in real-time based on current orbital angles
- Returns null for ship if player has no ships
- Route phase can be: "acceleration", "coast", "deceleration", or "complete"

## Player Ships

### Initiate Travel

**Endpoint:** `POST /player_ships/:id/travel`

Initiates travel from the ship's current location to a destination celestial object.

**Parameters:**
- `id` (path): The player ship ID
- `destination` (body): The name of the destination celestial object

**Request Body:**
```json
{
  "destination": "Mars"
}
```

**Response:**
```json
{
  "status": "success",
  "message": "Travel initiated to Mars",
  "route": {
    "id": 1,
    "destination": {
      "id": 24,
      "name": "Mars",
      "type": "planet"
    },
    "start_tick": 0,
    "arrival_tick": 5234,
    "total_ticks": 5234,
    "estimated_duration_seconds": 5234.0,
    "fuel_required": 150.5,
    "fuel_remaining": 849.5,
    "phases": {
      "acceleration": {
        "duration_ticks": 1000,
        "distance_km": 50000000
      },
      "coast": {
        "duration_ticks": 3234,
        "distance_km": 180000000
      },
      "deceleration": {
        "duration_ticks": 1000,
        "distance_km": 50000000
      }
    }
  }
}
```

**Error Responses:**

Ship already traveling:
```json
{
  "error": "Ship is already traveling"
}
```

Insufficient fuel:
```json
{
  "error": "Insufficient fuel",
  "required": 500.0,
  "available": 350.0
}
```

Destination not found:
```json
{
  "error": "Destination not found: Pluto"
}
```

**Example Usage:**
```bash
curl -X POST http://localhost:3000/player_ships/1/travel \
  -H "Content-Type: application/json" \
  -d '{"destination": "Mars"}'
```

**Notes:**
- Ship must be in "orbiting" state to initiate travel
- Calculates route using realistic orbital mechanics
- Deducts required fuel from ship
- Creates a Route record with all waypoints
- Updates ship state to "traveling"
- Route includes three phases: acceleration, coast, deceleration
- Arrival tick is when the ship will reach destination
- Uses the physics engine to calculate optimal trajectory

### Reset Player

**Endpoint:** `POST /players/:id/reset`

Resets a player's account by:
1. Removing all existing player ships and related data (routes, equipment, cargo)
2. Creating a new player ship with:
   - A starter ship template
   - Basic ion drive engine
   - Starting location at Earth
   - Full hull health and initial fuel
   - Orbiting state

**Parameters:**
- `id` (path): The player ID to reset

**Response:**
```json
{
  "status": "success",
  "player": {
    "id": 1,
    "name": "test_player"
  },
  "ship": {
    "id": 1,
    "name": "test_player's Ship",
    "state": "orbiting",
    "location": "Earth",
    "hull_health": 100.0,
    "fuel": 1000.0
  }
}
```

**Example Usage:**
```bash
curl -X POST http://localhost:3000/player/1/reset
```

**What Gets Created:**

1. **Star System (Sol)**
   - The Solar System

2. **Celestial Objects**
   - Sun (star, at origin)
   - Earth (planet, orbiting Sun at 149.6 million km)

3. **Ship Template (Starter Ship)**
   - Class: light_freighter
   - Base Mass: 10,000 kg
   - Max Hull Health: 100.0
   - Cargo Capacity: 5,000 kg / 50 m³
   - 1 engine slot

4. **Engine (Basic Ion Drive)**
   - Thrust: 100,000 N (100 kN)
   - Mass: 1,000 kg
   - Efficiency: 0.8

5. **Player Ship**
   - Named: "{player.username}'s Ship"
   - Location: Earth (orbiting)
   - State: orbiting
   - Hull Health: 100.0 (full)
   - Fuel: 1000.0
   - Equipped with Basic Ion Drive

## Testing

To test the endpoint logic without running the server:

```bash
cd server
bundle exec rake test:reset
```

This will create a test player and set up all the necessary objects.
