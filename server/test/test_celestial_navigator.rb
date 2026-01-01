#!/usr/bin/env ruby
require_relative "../config/environment"

puts "Testing CelestialNavigator..."
puts "=" * 50

# Find a player with a ship
player = Player.first
unless player
  puts "No player found. Creating test player..."
  player = Player.create!(username: "test_navigator", credits: 10000)
end

ship = player.player_ships.first
unless ship
  puts "No ship found. Please run: rake test:reset"
  exit 1
end

puts "Player: #{player.username}"
puts "Ship: #{ship.name}"
puts "Current state: #{ship.state}"
puts "Current location: #{ship.current_location.name}"
puts

# If ship is already traveling, wait for it to arrive
if ship.traveling?
  puts "Ship is already traveling to #{ship.destination.name}"
  puts "Skipping to test existing journey..."
else
  # Start a short journey
  puts "Starting travel to Moon (short journey for testing)..."

  # Make an API call to initiate travel
  require 'net/http'
  require 'json'

  uri = URI("http://localhost:3000/player_ships/#{ship.id}/travel")
  http = Net::HTTP.new(uri.host, uri.port)
  request = Net::HTTP::Post.new(uri.path, {'Content-Type' => 'application/json'})
  request.body = { destination: "Moon" }.to_json

  response = http.request(request)

  if response.code == "200"
    result = JSON.parse(response.body)
    puts "✓ Travel initiated!"
    puts "  Arrival tick: #{result['route']['arrival_tick']}"
    puts "  Total ticks: #{result['route']['total_ticks']}"
  else
    puts "✗ Failed to initiate travel: #{response.body}"
    exit 1
  end
end

# Reload ship to get updated state
ship.reload

puts "\nCurrent game state:"
game_state = GameState.instance
puts "  Current tick: #{game_state.current_tick}"
puts "  Ship state: #{ship.state}"
puts "  Arrival tick: #{ship.arrival_tick}"
puts

# Test CelestialNavigator methods
puts "Testing CelestialNavigator methods:"
puts "-" * 50

current_tick = game_state.current_tick

# Test current_position
position = CelestialNavigator.current_position(ship, current_tick)
if position
  puts "✓ Current position: (#{position[:x]}, #{position[:y]}) km"
else
  puts "✗ Could not get current position"
end

# Test current_velocity
velocity = CelestialNavigator.current_velocity(ship, current_tick)
if velocity
  puts "✓ Current velocity: #{velocity.round(2)} km/s"
else
  puts "✗ Could not get current velocity"
end

# Test current_phase
phase = CelestialNavigator.current_phase(ship, current_tick)
if phase
  puts "✓ Current phase: #{phase}"
else
  puts "✗ Could not get current phase"
end

# Test travel_progress
progress = CelestialNavigator.travel_progress(ship, current_tick)
if progress
  puts "✓ Travel progress:"
  puts "    Progress: #{progress[:progress_percent]}%"
  puts "    Elapsed: #{progress[:elapsed_ticks]} ticks"
  puts "    Remaining: #{progress[:remaining_ticks]} ticks"
else
  puts "✗ Could not get travel progress"
end

puts "\nAdvancing time to test ship arrival..."
puts "-" * 50

# Calculate how many ticks until arrival
ticks_to_arrival = ship.arrival_tick - current_tick
puts "Ticks until arrival: #{ticks_to_arrival}"

if ticks_to_arrival > 100
  puts "Journey is too long for this test. Advancing 100 ticks to test progress..."
  Universe.tick(100)

  ship.reload
  game_state.reload

  puts "After 100 ticks:"
  puts "  Current tick: #{game_state.current_tick}"
  puts "  Ship state: #{ship.state}"

  new_progress = CelestialNavigator.travel_progress(ship, game_state.current_tick)
  if new_progress
    puts "  Progress: #{new_progress[:progress_percent]}%"
    puts "  Phase: #{new_progress[:phase]}"
  end
else
  puts "Advancing to arrival..."
  Universe.tick(ticks_to_arrival + 1)

  ship.reload
  game_state.reload

  puts "After #{ticks_to_arrival + 1} ticks:"
  puts "  Current tick: #{game_state.current_tick}"
  puts "  Ship state: #{ship.state}"
  puts "  Current location: #{ship.current_location.name}"

  if ship.orbiting? && ship.current_location.name == "Moon"
    puts "\n✓ SUCCESS! Ship arrived at Moon and is now orbiting."
  else
    puts "\n✗ FAILED! Ship did not arrive correctly."
    puts "  Expected: orbiting at Moon"
    puts "  Got: #{ship.state} at #{ship.current_location.name}"
  end
end

puts "\nTest complete!"
