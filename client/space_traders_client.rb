#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'io/console'

class SpaceTradersClient
  API_HOST = 'localhost'
  API_PORT = 4567

  def initialize
    @running = true
    @last_status = nil


    Signal.trap("INT") { @running = false }
    Signal.trap("TERM") { @running = false }
  end

  def run
    print "=" * 80 + "\r\n"
    print "SPACE TRADERS CLIENT\r\n"
    print "=" * 80 + "\r\n"
    print "Commands:\r\n"
    print "  e - Travel to Earth\r\n"
    print "  m - Travel to Mars\r\n"
    print "  q - Quit\r\n"
    print "=" * 80 + "\r\n"
    print "\r\n"

    # Start status update loop in main thread
    loop do
      break unless @running

      # Update status
      fetch_and_display_status

      # Check for keyboard input (non-blocking with timeout)
      if IO.select([STDIN], nil, nil, 1.0)
        char = STDIN.getch
        handle_input(char)
      end

      sleep 0.1
    end

    print "\r\nGoodbye!\r\n"
  end

  private

  def fetch_and_display_status
    begin
      response = make_request('GET', '/status')

      if response.is_a?(Net::HTTPSuccess)
        status = JSON.parse(response.body)
        display_status(status)
        @last_status = status
      else
        print "Error fetching status: #{response.code} #{response.message}\r\n"
      end
    rescue Errno::ECONNREFUSED
      print "Cannot connect to server. Is the API server running on #{API_HOST}:#{API_PORT}?\r\n"
      sleep 2
    rescue => e
      print "Error: #{e.message}\r\n"
      sleep 2
    end
  end

  def display_status(status)
    # Clear screen
    print "\033[2J\033[H"

    output = []
    output << "=" * 80
    output << "SPACE TRADERS CLIENT"
    output << "=" * 80
    output << ""

    # Ship info
    ship = status['ship']
    output << "Ship: #{ship['name']}"
    output << "  State: #{ship['state']}"
    output << "  Hull: #{ship['hull_health']}%"
    output << "  Fuel: #{ship['fuel'].round(1)} kg"
    output << ""

    # Location info
    location = status['location']
    output << "Location: #{location['name']} (#{location['type']})"

    position = status['position']
    output << "  Position: (#{format_number(position['x'])}, #{format_number(position['y'])}) km"
    output << ""

    # Velocity info
    velocity = status['velocity']
    v_magnitude = Math.sqrt(velocity['x']**2 + velocity['y']**2)
    output << "Velocity: #{format_number(v_magnitude)} km/s"
    output << "  Vector: (#{format_number(velocity['x'])}, #{format_number(velocity['y'])}) km/s"
    output << ""

    # Destination info (if traveling)
    if status['destination']
      dest = status['destination']
      current_tick = status['current_tick']
      remaining_ticks = dest['arrival_tick'] - current_tick
      remaining_seconds = remaining_ticks
      remaining_minutes = (remaining_seconds / 60.0).round(1)

      output << "Destination: #{dest['name']}"
      output << "  Arrival tick: #{dest['arrival_tick']}"
      output << "  Time remaining: #{remaining_minutes} minutes (#{remaining_ticks} ticks)"
      output << ""
    end

    # Current tick
    output << "Current tick: #{status['current_tick']}" if status['current_tick']
    output << ""

    output << "=" * 80
    output << "Commands: [e]arth | [m]ars | [q]uit"
    output << "=" * 80

    # Print with proper line endings for raw mode
    print output.join("\r\n") + "\r\n"
  end

  def handle_input(char)
    case char.downcase
    when 'q'
      @running = false
    when 'e'
      travel_to('earth')
    when 'm'
      travel_to('mars')
    end
  end

  def travel_to(destination)
    begin
      response = make_request('POST', "/travel/#{destination}")
      result = JSON.parse(response.body)

      if response.is_a?(Net::HTTPSuccess)
        print "\r\n✓ #{result['message']}\r\n"
        print "  Travel time: #{result['travel_time_days']} days\r\n"
        sleep 1
      else
        print "\r\n✗ Error: #{result['error']}\r\n"
        sleep 2
      end
    rescue => e
      print "\r\n✗ Error: #{e.message}\r\n"
      sleep 2
    end
  end

  def make_request(method, path, body = nil)
    uri = URI("http://#{API_HOST}:#{API_PORT}#{path}")

    case method.upcase
    when 'GET'
      Net::HTTP.get_response(uri)
    when 'POST'
      req = Net::HTTP::Post.new(uri)
      req['Content-Type'] = 'application/json'
      req.body = body.to_json if body
      Net::HTTP.start(uri.hostname, uri.port) { |http| http.request(req) }
    end
  end

  def format_number(num)
    if num.abs >= 1_000_000
      "#{(num / 1_000_000.0).round(2)}M"
    elsif num.abs >= 1_000
      "#{(num / 1_000.0).round(2)}K"
    else
      num.round(2).to_s
    end
  end
end

# Run the client
if __FILE__ == $0
  # Set terminal to raw mode for non-blocking input
  STDIN.raw do |io|
    client = SpaceTradersClient.new
    client.run
  end
end
