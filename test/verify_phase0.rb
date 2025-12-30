#!/usr/bin/env ruby

require_relative "../lib/space_traders"

puts "=== Phase 0 Verification ==="
puts ""

# Test 1: Module loaded
puts "✓ SpaceTraders module loaded" if defined?(SpaceTraders)

# Test 2: Database connection
db = SpaceTraders::Database.connection
if db && db.test_connection
  puts "✓ Database connection works"
  puts "  - Database: #{db.opts[:database]}"
  puts "  - Adapter: #{db.adapter_scheme}"
else
  puts "✗ Database connection failed"
  exit 1
end

# Test 3: Environment
puts "✓ Environment: #{SpaceTraders.env}"

# Test 4: Root path
puts "✓ Root path: #{SpaceTraders.root}"

# Test 5: Verify directory structure
required_dirs = %w[
  lib/space_traders/models
  lib/space_traders/physics
  lib/space_traders/simulation
  lib/space_traders/api
  lib/space_traders/services
  lib/space_traders/validators
  db/migrations
  db/seeds
  test
  config
  bin
]

missing_dirs = required_dirs.reject { |dir| Dir.exist?(File.join(SpaceTraders.root, dir)) }
if missing_dirs.empty?
  puts "✓ All required directories exist"
else
  puts "✗ Missing directories: #{missing_dirs.join(', ')}"
  exit 1
end

# Test 6: Verify executables
executables = %w[bin/console bin/simulate]
missing_execs = executables.reject { |exec| File.executable?(File.join(SpaceTraders.root, exec)) }
if missing_execs.empty?
  puts "✓ All executables present and executable"
else
  puts "✗ Missing or non-executable: #{missing_execs.join(', ')}"
  exit 1
end

# Test 7: Verify Gemfile.lock exists
if File.exist?(File.join(SpaceTraders.root, "Gemfile.lock"))
  puts "✓ Gemfile.lock exists (bundle install completed)"
else
  puts "✗ Gemfile.lock missing"
  exit 1
end

puts ""
puts "=== Phase 0 Complete! ==="
puts ""
puts "Next steps:"
puts "  - Run 'bin/console' to open an interactive console"
puts "  - Run 'bundle exec rake test:smoke' to run tests"
puts "  - Proceed to Phase 1: Core Data Models & Schema"
