# Space Traders Server Setup

## Initial Setup

1. **Install dependencies:**
   ```bash
   bundle install
   ```

2. **Create and migrate database:**
   ```bash
   bundle exec rails db:create db:migrate
   ```

3. **Initialize the universe:**
   ```bash
   bundle exec rake universe:reset
   ```

   This creates the Sol system with:
   - Sun (star)
   - 8 planets (Mercury through Neptune)
   - 12 major moons
   - Realistic orbital parameters

4. **Verify universe setup:**
   ```bash
   bundle exec rake universe:summary
   ```

   You should see output like:
   ```
   === Universe Summary ===

   Sol:
     Stars: 1
       - Sun
     Planets: 8
       - Mercury
       - Venus
       - Earth (1 moons)
       - Mars (2 moons)
       - Jupiter (4 moons)
       - Saturn (1 moons)
       - Uranus
       - Neptune (1 moons)
     Total moons: 12
   ```

## Creating a Test Player

Use Rails console to create a player and initialize their ship:

```bash
bundle exec rails console
```

```ruby
# Create a player
player = Player.create!(username: "captain_jane", credits: 10000)

# You can also use the API endpoint (if server is running):
# POST http://localhost:3000/player/:id/reset
```

## Running the Server

### Start the Rails Server

```bash
bundle exec rails server
```

The server will start on `http://localhost:3000`

### Start the Universe Clock (Separate Process)

The universe clock advances time by running `Universe.tick` every second. Run it in a separate terminal:

```bash
bin/clock
```

Output:
```
Universe clock starting...
Press Ctrl+C to stop
---
[14:23:10] Tick 10 (0.003s) | Uptime: 10s
[14:23:20] Tick 20 (0.003s) | Uptime: 20s
[14:23:30] Tick 30 (0.003s) | Uptime: 30s
```

**Features:**
- Runs independently from the Rails server
- Updates all celestial object orbital positions every second
- Graceful shutdown with Ctrl+C
- Logs every 10 ticks to show it's running
- Tracks timing and uptime
- Auto-recovers from errors

**Note:** You need both processes running:
- Terminal 1: `bundle exec rails server` (handles API requests)
- Terminal 2: `bin/clock` (advances universe time)

**Alternative: Use Foreman**

If you have foreman installed, you can run both processes with one command:

```bash
gem install foreman
foreman start -f Procfile.dev
```

This starts both the Rails server and clock process together.

## API Endpoints

See [API.md](API.md) for full API documentation.

### Quick Test

```bash
# Create a player first
curl -X POST http://localhost:3000/player/1/reset
```

Expected response:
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

## Console Commands

### Universe Management

```ruby
# Reset the entire universe (WARNING: deletes all celestial objects!)
Universe.reset!

# View universe summary
Universe.print_summary

# Advance time by one tick (updates all orbital positions)
Universe.tick

# Advance by multiple ticks
Universe.tick(100)

# Check a planet's position before and after ticking
earth = CelestialObject.find_by(name: "Earth")
earth.absolute_position  # => { x: 149600000, y: 0 }
Universe.tick(3600)      # Advance 1 hour (3600 seconds)
earth.reload
earth.absolute_position  # => { x: ..., y: ... } (position will have changed)
```

### Player Management

```ruby
# Create a player
player = Player.create!(username: "ace_pilot", credits: 5000)

# Find a player
player = Player.find_by(username: "ace_pilot")

# View player's ships
player.player_ships

# Delete a player and all their ships
player.destroy
```

### Exploring Celestial Objects

```ruby
# Find Earth
earth = CelestialObject.find_by(name: "Earth")

# Get Earth's current position
earth.absolute_position
# => { x: 149600000, y: 0 } (or similar, depends on orbital angle)

# Find all planets
planets = CelestialObject.where(celestial_type: "planet")

# Find all moons of Jupiter
jupiter = CelestialObject.find_by(name: "Jupiter")
jupiter.children  # All objects orbiting Jupiter
```

## Development Tasks

### Run Tests

```bash
bundle exec rails test
```

### Reset Everything

To completely reset the database and start fresh:

```bash
bundle exec rails db:reset
bundle exec rake universe:reset
```

### Check Routes

```bash
bundle exec rails routes
```

## Troubleshooting

### "Universe not initialized!" error

If you get this error when calling `/player/:id/reset`:

```bash
bundle exec rake universe:reset
```

### Database locked errors

If you see SQLite database locked errors:

```bash
# Close all rails console sessions
# Then reset the database
bundle exec rails db:reset
bundle exec rake universe:reset
```

## Next Steps

After setup, you can:
1. Start the Rails server
2. Create players via the API or console
3. Initialize player ships with `/player/:id/reset`
4. Begin implementing travel, trading, and other game mechanics

See [API.md](API.md) for detailed API documentation.
