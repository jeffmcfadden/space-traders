require "sequel"
require_relative "config/database"

# Load custom rake tasks
Dir["lib/tasks/**/*.rake"].each { |task| load task }

namespace :db do
  desc "Run database migrations"
  task :migrate, [:version] do |t, args|
    Sequel.extension :migration

    db = SpaceTraders::Database.connect!

    if args[:version]
      puts "Migrating to version #{args[:version]}"
      Sequel::Migrator.run(db, "db/migrations", target: args[:version].to_i)
    else
      puts "Migrating to latest version"
      Sequel::Migrator.run(db, "db/migrations")
    end

    puts "Migration complete!"
  end

  desc "Rollback database migration"
  task :rollback do
    Sequel.extension :migration

    db = SpaceTraders::Database.connect!
    version = if db.tables.include?(:schema_info)
                db[:schema_info].first
              elsif db.tables.include?(:schema_migrations)
                db[:schema_migrations].order(:filename).last
              end

    if version
      current = version.is_a?(Hash) ? version[:version] : version
      target = current - 1

      puts "Rolling back from version #{current} to #{target}"
      Sequel::Migrator.run(db, "db/migrations", target: target)
      puts "Rollback complete!"
    else
      puts "No migrations to rollback"
    end
  end

  desc "Reset database (drop all tables and re-migrate)"
  task :reset do
    db = SpaceTraders::Database.connect!

    puts "Dropping all tables..."
    db.tables.each do |table|
      db.drop_table(table, cascade: true)
    end

    puts "Running migrations..."
    Rake::Task["db:migrate"].invoke
  end

  desc "Seed database with initial data"
  task :seed do
    require_relative "lib/space_traders"

    puts "Loading seed data..."
    Dir["db/seeds/*.rb"].sort.each do |seed_file|
      puts "  Loading #{File.basename(seed_file)}"
      load seed_file
    end
    puts "Seed data loaded!"
  end

  desc "Show current database version"
  task :version do
    db = SpaceTraders::Database.connect!

    if db.tables.include?(:schema_info)
      version = db[:schema_info].first[:version]
      puts "Current version: #{version}"
    elsif db.tables.include?(:schema_migrations)
      version = db[:schema_migrations].order(:filename).last
      puts "Current version: #{version[:filename]}" if version
    else
      puts "No migrations have been run"
    end
  end
end

namespace :test do
  desc "Run all tests"
  task :all do
    sh "bundle exec tldr"
  end

  desc "Run smoke test"
  task :smoke do
    sh "bundle exec tldr test/smoke_test.rb"
  end
end

desc "Open console with project loaded"
task :console do
  require_relative "lib/space_traders"
  require "pry"

  puts "Space Traders Console"
  puts "Environment: #{SpaceTraders.env}"
  puts "Database: #{SpaceTraders::Database.connection.opts[:database]}"

  Pry.start
end

desc "Start API server"
task :server do
  require_relative "lib/space_traders/api/app"

  SpaceTraders::API::App.run!
end

task default: "test:all"
