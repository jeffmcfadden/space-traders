source "https://rubygems.org"

ruby "~> 3.0"

# Core dependencies
gem "sequel", "~> 5.74"      # ORM for SQLite
gem "sqlite3", "~> 1.6"      # Database
gem "sinatra", "~> 3.1"      # API framework
gem "puma", "~> 6.4"         # Web server
gem "oj", "~> 3.16"          # Fast JSON parser
gem "rake", "~> 13.1"        # Task management
gem "logger"                 # Standard library logger

# Background jobs (for tick scheduler)
gem "rufus-scheduler", "~> 3.9"

# Development & Testing
group :development, :test do
  gem "tldr", "~> 0.7"       # Testing framework
  gem "rack-test", "~> 2.1"  # For API testing
  gem "pry", "~> 0.14"       # Better console
  gem "irb"                  # Interactive Ruby
end
