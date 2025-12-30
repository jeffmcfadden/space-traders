require "sequel"
require "logger"

module SpaceTraders
  class Database
    class << self
      attr_reader :connection

      def connect!(env = ENV["RACK_ENV"] || "development")
        @env = env
        @connection = Sequel.connect(database_url, connection_options)
        configure_connection
        @connection
      end

      def disconnect!
        @connection&.disconnect
        @connection = nil
      end

      private

      def database_url
        case @env
        when "test"
          "sqlite://db/space_traders_test.db"
        when "production"
          ENV["DATABASE_URL"] || "sqlite://db/space_traders.db"
        else
          "sqlite://db/space_traders_development.db"
        end
      end

      def connection_options
        {
          max_connections: 10,
          pool_timeout: 10,
          logger: logger
        }
      end

      def configure_connection
        # Enable foreign keys in SQLite
        @connection.run("PRAGMA foreign_keys = ON")

        # Performance optimizations for SQLite
        @connection.run("PRAGMA journal_mode = WAL")
        @connection.run("PRAGMA synchronous = NORMAL")
        @connection.run("PRAGMA cache_size = -64000")  # 64MB cache
        @connection.run("PRAGMA temp_store = MEMORY")

        # Sequel configuration
        Sequel.default_timezone = :utc
        Sequel::Model.plugin :timestamps, update_on_create: true
      end

      def logger
        return nil if @env == "test"

        logger = Logger.new($stdout)
        logger.level = @env == "development" ? Logger::DEBUG : Logger::INFO
        logger
      end
    end
  end
end
