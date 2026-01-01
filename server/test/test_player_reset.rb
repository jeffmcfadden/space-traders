#!/usr/bin/env ruby
require_relative "../config/environment"

# Create a test player
player = Player.find_or_create_by!(username: "test_player") do |p|
  p.credits = 1000
end

puts "Created player: #{player.username} (ID: #{player.id})"

# Simulate calling the reset action
controller = PlayersController.new
controller.params = ActionController::Parameters.new(id: player.id)

begin
  controller.reset
  puts "\n✓ Reset successful!"

  # Verify the results
  player.reload
  ship = player.player_ships.first

  if ship
    puts "\nPlayer Ship Details:"
    puts "  Name: #{ship.name}"
    puts "  State: #{ship.state}"
    puts "  Location: #{ship.current_location.name}"
    puts "  Hull Health: #{ship.hull_health}"
    puts "  Fuel: #{ship.fuel}"
    puts "  Equipment count: #{ship.equipment.count}"

    if ship.equipment.any?
      equipment = ship.equipment.first
      engine = Engine.find(equipment.equipment_id)
      puts "  Engine: #{engine.name} (#{engine.thrust}N thrust)"
    end
  else
    puts "✗ No ship created!"
  end

rescue => e
  puts "\n✗ Error: #{e.message}"
  puts e.backtrace.first(5)
end
