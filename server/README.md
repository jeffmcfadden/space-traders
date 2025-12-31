# Space Traders Server

The Space Traders game server with REST API.

## Running the Server

```bash
cd server
ruby api_server.rb
```

The server will:
- Start on `http://localhost:4567`
- Automatically create a test world if needed (Sun, Earth, Mars)
- Run a background tick thread that advances game time every second
- Check for arriving ships and update their state

## API Endpoints

### GET /status
Returns the current status of the player's ship including:
- Ship info (name, state, hull health, fuel)
- Current location
- Position (x, y coordinates in km)
- Velocity (magnitude and vector in km/s)
- Destination and arrival time (if traveling)
- Current game tick

### POST /travel/:destination
Initiates travel to a destination planet.

Parameters:
- `:destination` - Planet name (earth, mars, etc.)

Returns:
- Success message
- Travel time in days
- Arrival tick

## Game Tick System

The server runs a background thread that:
1. Advances the game tick by 1 every second (1 tick = 1 simulated second)
2. Checks for ships that have reached their destination
3. Updates ship state from "traveling" to "orbiting" when arrived

## Notes

- The server uses SQLite for persistence
- Position and velocity are calculated in real-time based on the ship's Route
- Routes are stored when travel is initiated and used to interpolate position during flight
