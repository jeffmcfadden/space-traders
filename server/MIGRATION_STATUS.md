# Migration Status: Server to Rails

## Completed

### Structure
✅ Rails app created in `/rails` directory
✅ Physics engine copied to `lib/space_traders/physics/` (6 files - all POROs)

### Models Generated (with migrations)
✅ GameState - **FULLY MIGRATED** with business logic
✅ Player
✅ StarSystem
✅ CelestialObject
✅ Ship
✅ Engine
✅ PlayerShip
✅ PlayerShipEquipment
✅ Route

## Still Needed

### 1. Complete Model Business Logic
The models have been generated but need the business logic copied from Sequel versions:

**Priority (needed for API to work):**
- [x] CelestialObject - **FULLY MIGRATED** with absolute_position, update_orbital_position!, type helpers
- [x] PlayerShip - **FULLY MIGRATED** with associations, state helpers, cargo/equipment methods
- [ ] PlayerShipEquipment - add associations
- [x] Route - **FULLY MIGRATED** with position_at_tick, velocity_at_tick, phase_at_tick methods
- [ ] Player - add validations
- [ ] Ship - add validations
- [ ] Engine - add validations

**Lower Priority:**
- [ ] Armor, Resource, Item, Market, MarketInventory, Transaction, Quest, PlayerQuest, TripCalculation, TripSolution

### 2. Update Migrations
Most migrations need proper column types and constraints:
- [ ] Change `integer` to `bigint` for large position coordinates
- [ ] Add NOT NULL constraints
- [ ] Add default values
- [ ] Add indexes
- [ ] Add foreign key constraints

###3. Create Rails API Controller
- [ ] Port the Sinatra API endpoints to Rails controllers
- [ ] Add routes
- [ ] Start background tick thread

### 4. Missing Models
These weren't generated yet but exist in server:
- [ ] Armor
- [ ] Resource
- [ ] Item
- [ ] Market
- [ ] MarketInventory
- [ ] PlayerShipCargo
- [ ] Transaction
- [ ] Quest
- [ ] PlayerQuest
- [ ] TripCalculation
- [ ] TripSolution

## Quick Start Guide

### To finish the migration:

1. **Update CelestialObject model:**
```ruby
# Copy logic from server/lib/space_traders/models/celestial_object.rb
# Key methods: absolute_position, update_orbital_position!, type helpers
```

2. **Update PlayerShip model:**
```ruby
# Copy from server/lib/space_traders/models/player_ship.rb
# Key: associations, state machine, equipment/cargo methods
```

3. **Update Route model:**
```ruby
# Copy from server/lib/space_traders/models/route.rb
# All position/velocity calculation methods
```

4. **Run migrations:**
```bash
cd rails
bin/rails db:migrate
```

5. **Create API controller:**
```bash
bin/rails g controller Api::V1::Status
# Port endpoints from server/api_server.rb
```

## Files to Reference

**Sequel Models:** `server/lib/space_traders/models/*.rb`
**Physics Engine:** Already copied to `rails/lib/space_traders/physics/`
**API Server:** `server/api_server.rb` - port to Rails controller

## Notes

- The physics engine (POROs) is already copied and ready to use
- GameState model is fully working as an example
- Focus on getting the API working first, then add remaining models as needed
