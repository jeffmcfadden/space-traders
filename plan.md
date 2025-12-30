# Space Traders MMORPG - Implementation Plan

## Project Overview

A Ruby-based experimental MMORPG space trading game with:
- SQLite database backend
- Tick-based simulation with Keplerian orbital mechanics
- Physics-based travel with constant acceleration
- Complex economy system with markets and trading
- Mining and resource gathering
- Quest system
- API-first design with text-based UI for testing

**Current State:** Empty project (only Gemfile with source defined, no code exists)

---

## Key Architectural Decisions

### Technology Stack
- **ORM:** Sequel (better SQLite performance, lighter than ActiveRecord)
- **API Framework:** Sinatra (minimal overhead for API-only)
- **Testing:** TLDR gem (https://github.com/tendersearls/tldr), which is 
  mostly minitest compatible.
- **Background Jobs:** TBD. Deferring to future when we need it.
- **JSON:** Oj (fast parsing)
- **Server:** Puma

### Core Design Choices
- **Coordinate System:** Polar coordinates (r, θ) for simplified circular orbits
- **Physics:** Simplified Keplerian mechanics with circular orbits only
- **Time Model:** Tick-based simulation (adjustable tick rate, default 1s)
- **Fuel System:** Matter-to-energy conversion with engine efficiency rating
- **Damage:** Accumulates during travel based on distance and armor protection

### Units
- Distance: kilometers (km)
- Mass: kilograms (kg)
- Volume: cubic meters (m³)
- Time: seconds per tick
- Force: Newtons (N)
- Energy: Joules (J)

---

## Implementation Phases

### Phase 0: Project Foundation ✅ COMPLETE

**Status:** Completed December 30, 2025

Established Ruby project structure, testing framework (TLDR), database tooling (Sequel + SQLite), Rakefile tasks, and executables. All success criteria met.

**Details:** See `docs/completed_work.md`

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 1: Core Data Models & Schema ✅ COMPLETE

**Status:** Completed December 30, 2025

Implemented 17 database migrations and corresponding Sequel models with validations, associations, and business logic. All models support CRUD operations with proper foreign key relationships, indexes, and state machines. Used module mixin pattern for shared model behavior.

**Details:** See `docs/completed_work.md`

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 2: Physics Engine & Orbital Mechanics ✅ COMPLETE

**Status:** Completed December 30, 2025

Implemented 6 physics modules with comprehensive calculations for orbital mechanics, travel planning, fuel consumption, and damage. All 60 unit tests passing with 100% coverage.

**Details:** See `docs/completed_work.md`

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 2.5: Main Server Architecture ✅ COMPLETE

**Status:** Completed December 30, 2025

Implemented multi-process server architecture with MainLoop (tick processing), APIServer (HTTP API), and TripCalculator (async route calculations). Full signal handling for graceful shutdown. All 70 tests passing.

**Details:** See `docs/completed_work.md`

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 2.5 (Original Plan): Main Server Architecture

Our server architecture is going to have multiple processes

1. MainLoop — this process handles each 'tick' event
2. APIServer — this process handles incoming API requests, running via sinatra
3. TripCalculator — this process handles pending trip calculations, which can be math intensive and we don't want blocking the primary loop. The TripCalculator process checks for pending TripCalculations up to 2Hz (but no faster). Then, it calculates the estimated position of the destination given the trip duration, honing in on a value that is "close enough" for our game. Once it has the position, it calls to the API server with a Solution for the Trip, including total distance, total ticks, starting point, ending point, any coasting points, acceleration rates, etc. Those are all values the main loop will use to update the position of a traveling ship across its journey. Then the ship reaches the "final tick" time of its journey, it's position is automatially updated to the destination, ignoring any initial calculation error.

Upon starting our server (`bin/server`) the 3 sub processes should be kicked 
off and start running. The main server should trap the Kill/Quit signals, 
and try to exit gracefully by shutting down the other processes before exiting.

We will want tests that cover each of these three main subprocesses in 
isolation, and we will want a manual test (that does *not* use TLDR) that 
spins up the server to make sure it starts, then sends a Quit signal to it 
so that it shuts down safely. 

---

ALWAYS PAUSE BETWEEN PHASES

---


### Phase 3: Simulation Engine (Week 6)

**Objective:** Implement tick-based game loop to process all game state updates

**Core Components:**
```
lib/space_traders/simulation/
├── tick_engine.rb          # Main simulation loop
├── ship_processor.rb       # Process all ship states
├── market_processor.rb     # Update market dynamics
├── event_processor.rb      # Handle time-based events
└── scheduler.rb            # Rufus scheduler wrapper
```

**Tick Processing Order:**
1. Increment game tick counter
2. Update celestial object positions (orbital mechanics)
3. Process ships:
   - Traveling ships: check arrival_tick, transition to orbiting, apply damage
   - Mining ships: extract resources, add to cargo
   - Orbiting ships: update position to match location
4. Process markets: adjust prices, respawn inventory (future)
5. Process quests: check completion conditions

**Ship State Machine:**
- **orbiting** → traveling (initiate travel), mining (start mining), jumping (use gate)
- **traveling** → orbiting (arrive at destination)
- **mining** → orbiting (stop mining)
- **jumping** → orbiting (gate transition)

**Scheduler:**
- Uses Rufus-scheduler for tick execution
- Configurable tick rate (default 1 second)
- Command: `bin/simulate start|step|status`

**Error Handling:**
- All tick processing in database transaction
- Rollback on errors to maintain consistency
- Comprehensive logging

**Success Criteria:**
- Simulation processes ticks without errors
- Ship states transition correctly
- Celestial objects move smoothly
- No performance degradation over time
- Comprehensive logging for debugging

**Critical Files:**
- `lib/space_traders/simulation/tick_engine.rb`
- `lib/space_traders/simulation/ship_processor.rb`
- `bin/simulate` - Command-line interface

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 4: API Layer (Week 7-8)

**Objective:** Build RESTful API for all game interactions

**API Structure:**
```
lib/space_traders/api/
├── app.rb                  # Main Sinatra application
├── routes/
│   ├── players.rb
│   ├── ships.rb
│   ├── navigation.rb
│   ├── markets.rb
│   ├── quests.rb
│   └── systems.rb
├── middleware/
│   ├── authentication.rb
│   └── error_handler.rb
├── serializers/
│   ├── player_serializer.rb
│   ├── ship_serializer.rb
│   └── market_serializer.rb
└── validators/
```

**Key Endpoints:**

**Players:**
- `POST /players` - Create player
- `GET /players/:id` - Get player details
- `GET /players/:id/ships` - List player's ships

**Navigation:**
- `POST /ships/:id/travel` - Initiate travel to destination
- `GET /ships/:id/position` - Get current position
- `POST /ships/:id/jump` - Jump through gate

**Markets:**
- `GET /markets/:id/inventory` - List market offerings
- `POST /markets/:id/buy` - Purchase item/resource
- `POST /markets/:id/sell` - Sell item/resource

**Systems:**
- `GET /systems` - List star systems
- `GET /systems/:id/objects` - List celestial objects
- `GET /objects/:id` - Get object details

**Authentication:**
- Token-based (Bearer token in Authorization header)
- Simple username token initially (upgrade to JWT later)

**Validation:**
- Ship ownership verification
- Location verification (must be at market to trade)
- State verification (must be orbiting to start travel)
- Resource validation (sufficient fuel, cargo space, credits)

**Error Responses:**
- Consistent JSON error format
- Appropriate HTTP status codes (400, 401, 403, 404, 500)
- Descriptive error messages

**Success Criteria:**
- All endpoints functional
- Proper authentication/authorization
- Input validation working
- Clear error messages
- 90%+ test coverage for routes

**Critical Files:**
- `lib/space_traders/api/app.rb`
- `lib/space_traders/api/routes/navigation.rb`
- `lib/space_traders/api/routes/markets.rb`
- `config.ru` - Rack configuration


---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 5: Market & Trading System (Week 9)

**Objective:** Implement buy/sell transactions with inventory management

**Trading Service:**
```ruby
lib/space_traders/services/trading_service.rb
```

**Key Features:**
1. **Buy Transactions:**
   - Validate market has inventory
   - Check player has credits
   - Verify cargo space (mass AND volume)
   - Deduct credits
   - Add to ship cargo
   - Update market inventory
   - Record transaction

2. **Sell Transactions:**
   - Validate ship has cargo
   - Check market can accept (max_quantity limit)
   - Add credits
   - Remove from cargo
   - Update market inventory
   - Record transaction

**Cargo Validation:**
- Check total mass: current + new <= capacity_mass
- Check total volume: current + new <= capacity_volume
- Resources have mass_per_unit and volume_per_unit
- Items have mass and volume

**Market Inventory:**
- Polymorphic: can sell Resources, Items, Ships, Engines, Armor
- Each item has buy_price (player buys from market) and sell_price (player sells to market)
- Track current_quantity, min_quantity, max_quantity
- Markets can refuse to buy if at max capacity

**Transaction Audit:**
- Record all trades in transactions table
- Track player_id, market_id, type, amount, details
- Enable economic analysis and debugging

**Success Criteria:**
- Buy/sell transactions work correctly
- Cargo constraints enforced (both mass and volume)
- Credit transactions accurate
- Market inventory updates properly
- Transaction history tracked
- Error handling for edge cases

**Critical Files:**
- `lib/space_traders/services/trading_service.rb`
- `lib/space_traders/api/routes/markets.rb`

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 6: Mining System (Week 10)

**Objective:** Implement mining mechanics for resource extraction

**Mining Service:**
```ruby
lib/space_traders/services/mining_service.rb
```

**Mining Flow:**
1. **Start Mining:**
   - Validate ship has mining rigs
   - Validate location is mineable
   - Validate ship state is orbiting
   - Transition to mining state

2. **Each Tick (in simulation):**
   - Calculate mining rate (sum of all mining rig rates)
   - Determine available resources at location
   - Extract resources based on rate
   - Add to cargo (respecting capacity)

3. **Stop Mining:**
   - Transition back to orbiting state

**Mineable Locations:**
- Asteroids: Iron Ore, other ores
- Moons: Ice, rare materials
- Configuration per celestial object

**Mining Rigs:**
- Items with type 'mining_rig'
- Have 'mining_rate' attribute
- Installed in mining_rig_slots on ship

**Cargo Auto-Management:**
- Mining automatically adds to cargo
- Stops if cargo full (or switches to error state)

**Success Criteria:**
- Mining starts/stops correctly
- Resources extracted each tick at correct rate
- Cargo updated properly
- Only mineable objects work
- Mining rig requirements enforced

**Critical Files:**
- `lib/space_traders/services/mining_service.rb`
- `lib/space_traders/simulation/ship_processor.rb` (update for mining)

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 7: Seed Data & Star Systems (Week 11)

**Objective:** Populate database with game universe data

**Seed Files:**
```
db/seeds/
├── 001_resources.rb          # Fuel, ores, refined materials
├── 002_items.rb              # Weapons, mining rigs, modules
├── 003_ships.rb              # Ship classes
├── 004_engines.rb            # Engine types
├── 005_armor.rb              # Armor types
├── 006_solar_system.rb       # Sun, planets, moons, asteroids
├── 007_centauri_system.rb    # Alpha Centauri system
├── 008_gates.rb              # Link systems together
├── 009_markets.rb            # Markets at various locations
└── 010_starter_content.rb    # Starter ship, tutorial quest
```

**Solar System Data:**
- Sun (star, center)
- Planets: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune
- Major moons: Luna, Phobos, Deimos, Io, Europa, Titan, etc.
- Dwarf planets: Ceres, Pluto
- Selected asteroids in asteroid belt
- Gates: 1 gate far from Sun

**Alpha Centauri System:**
- Alpha Centauri A & B (binary star - simplified as single star)
- Proxima Centauri
- Fictional planets and moons
- Gates: 1 gate linking back to Solar System

**Orbital Parameters:**
- Use real orbital distances (scaled if needed for gameplay)
- Calculate angular_velocity from orbital period: ω = 2π / T
- Initialize orbital_angle randomly for variety

**Market Distribution:**
- Earth: Major commodity market, shipyard
- Mars: Resource market, equipment shop
- Asteroid belt stations: Mining equipment
- Outer moons: Specialized items

**Starter Configuration:**
- New players start at Earth
- Given basic ship with fuel and minimal equipment
- Starting credits: 10,000
- Tutorial quest available

**Success Criteria:**
- Both star systems fully populated
- All major celestial objects present with correct orbital parameters
- Markets stocked with appropriate inventory
- Starter ships and equipment available
- Gates properly linked between systems

**Critical Files:**
- `db/seeds/*.rb` - All seed files
- `Rakefile` - Add `rake db:seed` task

---

ALWAYS PAUSE BETWEEN PHASES

---

### Phase 8: Quest System (Week 12)

**Objective:** Implement basic quest framework

**Quest Service:**
```ruby
lib/space_traders/services/quest_service.rb
```

**Basic Quest Types:**
1. **Delivery Quest:**
   - Requirements: { deliver: { resource_id: X, quantity: N, location_id: Y } }
   - Check completion: Ship at location with cargo

2. **Mining Quest:**
   - Requirements: { mine: { resource_id: X, quantity: N } }
   - Check completion: Have resources in cargo

3. **Exploration Quest:**
   - Requirements: { visit: { location_id: X } }
   - Check completion: Ship at location

**Quest Flow:**
1. Player accepts quest (POST /quests/:id/accept)
2. Quest added to player_quests with status 'active'
3. Player completes objectives
4. Player submits completion (POST /quests/:id/complete)
5. Validate completion conditions
6. Award credit_reward
7. Update status to 'completed'

**Quest Progress:**
- Stored as JSON in player_quests.progress
- Updated as player makes progress
- API endpoint to check progress

**Future Extensions:**
- Item rewards
- Reputation/faction rewards
- Chain quests
- Dynamic quest generation

**Success Criteria:**
- Basic quest types work (delivery, mining, exploration)
- Quest acceptance and completion flow functional
- Rewards properly awarded
- Progress tracking works

**Critical Files:**
- `lib/space_traders/services/quest_service.rb`
- `lib/space_traders/api/routes/quests.rb`

---

### Phase 9: Polish & Testing (Week 13-14)

**Objective:** Integration testing, optimization, documentation, and balance

**Tasks:**
1. **Integration Testing:**
   - Full gameplay scenarios (new player → trade → mine → quest)
   - Multi-ship management
   - Cross-system travel
   - Market dynamics

2. **Performance Optimization:**
   - Profile tick processing speed
   - Optimize database queries (add indexes)
   - Batch process ships where possible
   - Target: <1s per tick with 1000 ships

3. **Gameplay Balancing:**
   - Adjust travel times (not too boring)
   - Balance fuel costs vs profits
   - Price equilibrium in markets
   - Quest reward scaling

4. **Documentation:**
   - API documentation (endpoints, parameters, responses)
   - README with setup instructions
   - Architecture overview
   - Gameplay guide

5. **Bug Fixes:**
   - Edge cases in physics calculations
   - Race conditions in tick processing
   - State machine edge cases
   - Cargo overflow handling

6. **Admin Tools:**
   - Console commands for debugging
   - Game state inspection
   - Manual market adjustment
   - Player management

**Success Criteria:**
- All integration tests pass
- Performance targets met
- Gameplay feels balanced
- Documentation complete
- Known bugs fixed


---

## Testing Strategy

### Unit Tests (~70%)
- Model validations and methods
- Physics calculations (orbital, travel, fuel, damage)
- Service object logic
- Utility functions

### Integration Tests (~20%)
- API endpoints with full request/response cycle
- Multi-step workflows (buy → travel → sell)
- Database transactions
- State transitions

### System Tests (~10%)
- Full game scenarios
- Tick processing with multiple ships
- End-to-end flows

### Coverage Target
- Overall: ~90%+
- Critical paths: 100% (physics, trading, travel)

---

## Risk Mitigation

### Technical Risks

**Risk:** Physics calculations too slow
- **Mitigation:** Profile early, optimize hot paths, consider caching
- **Fallback:** Reduce simulation frequency or parallelize

**Risk:** SQLite performance with many players
- **Mitigation:** Connection pooling, optimize indexes, batch operations
- **Fallback:** Migrate to PostgreSQL if needed

**Risk:** Tick processing takes too long
- **Mitigation:** Batch ship processing, profile and optimize
- **Fallback:** Reduce tick frequency (2-5 seconds)

### Gameplay Risks

**Risk:** Travel times too long/boring
- **Mitigation:** Adjustable coast periods, background automation
- **Fallback:** Reduce distances or increase engine thrust

**Risk:** Economy imbalance
- **Mitigation:** Extensive testing, configurable prices
- **Fallback:** Admin tools to adjust markets dynamically

**Risk:** Fuel scarcity makes game unplayable
- **Mitigation:** Abundant fuel markets, generous starter fuel
- **Fallback:** Reduce fuel consumption rates

---

## Performance Targets

- **API Response:** < 100ms (p95)
- **Tick Processing:** < 1 second with 1000 ships
- **Database Queries:** < 10ms
- **Concurrent Players:** 100+ supported

---

## Future Enhancements (Post-MVP)

1. **Combat System** - Weapons, shields, PvE, PvP
2. **Factions & Reputation** - Political dynamics
3. **Advanced Quests** - Story campaigns, procedural generation
4. **Ship Crafting** - Build custom ship designs
5. **Player Trading** - Direct player-to-player markets
6. **Alliances** - Guilds and cooperation mechanics
7. **Web UI** - Browser-based interface
8. **Real-time Events** - Dynamic universe events (comets, storms)
9. **Leaderboards** - Rankings and achievements
10. **Modding Support** - User-created content

---

## Development Order & Dependencies

```
Phase 0 (Foundation)
    ↓
Phase 1 (Models)
    ↓
Phase 2 (Physics) ──→ Phase 3 (Simulation)
    ↓                      ↓
Phase 4 (API) ←───────────┘
    ↓
Phase 5 (Trading) ──→ Phase 6 (Mining)
    ↓                      ↓
Phase 7 (Seed Data) ←──────┘
    ↓
Phase 8 (Quests)
    ↓
Phase 9 (Polish)
```

**Critical Path:** 0 → 1 → 2 → 3 → 4
**Parallel Opportunities:** 5 & 6 can run parallel; 7 can start after 1

---

## Next Steps

1. **Immediate:** Update Gemfile with dependencies
2. **Day 1:** Set up project structure and database configuration
3. **Week 1:** Complete Phase 0 - have working console and test suite
4. **Week 2:** Begin database migrations and core models

---

## Critical Files Reference

### Foundation
- `Gemfile` - Add all dependencies
- `config/database.rb` - Sequel + SQLite setup
- `lib/space_traders.rb` - Main entry point and module setup
- `bin/console` - IRB with project loaded
- `Rakefile` - Migration and task definitions

### Models
- `lib/space_traders/models/base.rb` - Base model class
- `lib/space_traders/models/game_state.rb` - Singleton tick management
- `lib/space_traders/models/player_ship.rb` - Core gameplay object
- All migration files in `db/migrations/`

### Physics & Simulation
- `lib/space_traders/physics/orbital_calculator.rb` - Orbital mechanics
- `lib/space_traders/physics/travel_calculator.rb` - Travel physics
- `lib/space_traders/simulation/tick_engine.rb` - Main game loop
- `lib/space_traders/simulation/ship_processor.rb` - Ship state machine

### API
- `lib/space_traders/api/app.rb` - Sinatra application
- `lib/space_traders/api/routes/navigation.rb` - Travel endpoints
- `lib/space_traders/api/routes/markets.rb` - Trading endpoints

### Services
- `lib/space_traders/services/trading_service.rb` - Buy/sell logic
- `lib/space_traders/services/mining_service.rb` - Mining mechanics
- `lib/space_traders/services/quest_service.rb` - Quest system

---

## Success Metrics

**MVP Complete When:**
- ✓ Player can create account and get starter ship
- ✓ Ship can travel between planets/moons in Solar System
- ✓ Markets allow buying and selling resources
- ✓ Mining extracts resources from asteroids
- ✓ Ship can travel to Alpha Centauri via gate
- ✓ Basic quest can be accepted and completed
- ✓ Simulation runs continuously without errors
- ✓ Physics calculations are accurate
- ✓ API is fully functional and documented

**Quality Gates:**
- Test coverage ≥ 90%
- Tick processing < 1 second
- API responses < 100ms
- Zero known critical bugs
- Complete API documentation
