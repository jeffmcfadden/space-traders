namespace :universe do
  desc "Reset the universe - creates Sol system with all planets and major moons"
  task reset: :environment do
    Universe.reset!
  end

  desc "Show universe summary"
  task summary: :environment do
    Universe.print_summary
  end

  desc "Advance time by one or more ticks"
  task :tick, [:count] => :environment do |t, args|
    ticks = (args[:count] || 1).to_i
    puts "Advancing universe by #{ticks} tick(s)..."
    Universe.tick(ticks)
    puts "Universe tick complete!"
  end
end
