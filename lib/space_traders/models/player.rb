require "securerandom"

module SpaceTraders
  module Models
    class Player < Sequel::Model
      include BaseMethods
      one_to_many :player_ships
      one_to_many :transactions
      one_to_many :player_quests

      def validate
        super
        validates_presence [:username, :credits]
        validates_unique :username
        validates_unique :token if token
        validates_min_value 0, :credits
      end

      def before_create
        super
        self.token ||= SecureRandom.hex(32)
      end

      # Add credits
      def add_credits(amount)
        raise ArgumentError, "Amount must be positive" if amount <= 0
        update(credits: credits + amount)
      end

      # Deduct credits
      def deduct_credits(amount)
        raise ArgumentError, "Amount must be positive" if amount <= 0
        raise ArgumentError, "Insufficient credits" if credits < amount
        update(credits: credits - amount)
      end

      # Check if player can afford
      def can_afford?(amount)
        credits >= amount
      end
    end
  end
end

# == Schema Information
#
# Table name: players
#
#  id         :integer, primary key, not null
#  username   :string, not null
#  token      :string, not null
#  credits    :decimal, not null, default: 10000.0
#  created_at :datetime, not null
#  updated_at :datetime, not null
#
# Indexes:
#  players_token_index UNIQUE (token)
#  players_username_index UNIQUE (username)
#  sqlite_autoindex_players_2 UNIQUE (token)
#  sqlite_autoindex_players_1 UNIQUE (username)
#
