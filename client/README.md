# Space Traders Client

A simple terminal-based client for the Space Traders game.

## Setup

### 1. Start the API Server

In one terminal, from the project root:

```bash
cd server
ruby api_server.rb
```

The server will start on `http://localhost:4567`

### 2. Start the Client

In another terminal, from the project root:

```bash
cd client
ruby space_traders_client.rb
```

## Usage

The client will automatically:
- Connect to the API server
- Create a test player and ship if needed
- Display ship status updates every second

### Commands

- **e** - Travel to Earth
- **m** - Travel to Mars
- **q** - Quit

### Status Display

The client shows:
- Ship name, state, hull health, and fuel
- Current location (planet name and type)
- Position coordinates in km
- Velocity magnitude and vector
- Destination and arrival time (when traveling)

## Notes

- The server automatically creates a test world with Sun, Earth, and Mars if needed
- Your ship starts at Earth
- Travel commands are rejected if you're already traveling
- Status updates every 1 second
