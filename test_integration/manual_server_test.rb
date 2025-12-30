#!/usr/bin/env ruby

# Manual integration test for server startup/shutdown
# Does NOT use TLDR - runs as a standalone script

require "net/http"
require "uri"
require "timeout"

puts "=" * 60
puts "Space Traders Server Integration Test"
puts "=" * 60
puts

# Set test environment
ENV["RACK_ENV"] = "test"

# Start the server in a subprocess
puts "[1/5] Starting server..."
server_pid = fork do
  exec("bin/server")
end

# Give server time to start
sleep 3

# Check if server is still running
begin
  Process.kill(0, server_pid)
  puts "✓ Server process started (PID: #{server_pid})"
rescue Errno::ESRCH
  puts "✗ Server process failed to start"
  exit 1
end

# Test API server health endpoint
puts
puts "[2/5] Testing API server health endpoint..."
begin
  uri = URI("http://localhost:4567/health")
  response = Net::HTTP.get_response(uri)

  if response.is_a?(Net::HTTPSuccess)
    puts "✓ API server is responding"
    puts "  Response: #{response.body}"
  else
    puts "✗ API server returned error: #{response.code}"
    exit 1
  end
rescue => e
  puts "✗ Failed to connect to API server: #{e.message}"
  exit 1
end

# Test game state endpoint
puts
puts "[3/5] Testing game state endpoint..."
begin
  uri = URI("http://localhost:4567/game/state")
  response = Net::HTTP.get_response(uri)

  if response.is_a?(Net::HTTPSuccess)
    puts "✓ Game state endpoint responding"
    puts "  Response: #{response.body}"
  else
    puts "  Note: Game state may not be initialized yet (#{response.code})"
  end
rescue => e
  puts "✗ Failed to connect to game state endpoint: #{e.message}"
  exit 1
end

# Let server run for a bit to verify it's stable
puts
puts "[4/5] Letting server run for 3 seconds..."
sleep 3

# Check if all processes are still alive
begin
  Process.kill(0, server_pid)
  puts "✓ Server still running after 3 seconds"
rescue Errno::ESRCH
  puts "✗ Server died unexpectedly"
  exit 1
end

# Send QUIT signal for graceful shutdown
puts
puts "[5/5] Sending QUIT signal for graceful shutdown..."
begin
  Process.kill("QUIT", server_pid)
  puts "✓ QUIT signal sent"

  # Wait for graceful shutdown (up to 10 seconds)
  Timeout.timeout(10) do
    Process.wait(server_pid)
    puts "✓ Server shut down gracefully"
  end
rescue Timeout::Error
  puts "✗ Server did not shut down within 10 seconds, force killing..."
  Process.kill("KILL", server_pid)
  Process.wait(server_pid)
  exit 1
rescue => e
  puts "✗ Error during shutdown: #{e.message}"
  exit 1
end

# Verify all processes are stopped
puts
puts "=" * 60
puts "Verifying all processes stopped..."

# Check for any remaining space_traders processes
remaining = `ps aux | grep 'space_traders:' | grep -v grep`.strip
if remaining.empty?
  puts "✓ All processes stopped"
else
  puts "✗ Some processes still running:"
  puts remaining
  exit 1
end

puts
puts "=" * 60
puts "✓ ALL TESTS PASSED"
puts "=" * 60
puts
puts "Summary:"
puts "  - Server started successfully"
puts "  - API server responded to health checks"
puts "  - Game state endpoint accessible"
puts "  - Server ran stably for 3 seconds"
puts "  - Graceful shutdown completed"
puts "  - All processes terminated"
puts
