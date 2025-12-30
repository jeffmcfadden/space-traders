module SpaceTraders
  module Models
    class Transaction < Sequel::Model
      include BaseMethods
      VALID_TYPES = %w[buy sell].freeze

      many_to_one :player
      many_to_one :market

      plugin :timestamps, update_on_create: false  # Only created_at

      def validate
        super
        validates_presence [:player_id, :transaction_type, :item_type, :item_id, :quantity, :unit_price, :total_amount]
        validates_includes VALID_TYPES, :transaction_type
        validates_min_value 1, :quantity
        validates_min_value 0, :unit_price
        validates_min_value 0, :total_amount
      end

      # Parse details JSON
      def parsed_details
        details ? Oj.load(details) : {}
      rescue Oj::ParseError
        {}
      end

      # Set details as JSON
      def set_details(data)
        self.details = Oj.dump(data)
      end
    end
  end
end

# == Schema Information
#
# Table name: transactions
#
#  id               :integer, primary key, not null
#  player_id        :integer, not null
#  market_id        :integer
#  transaction_type :string, not null
#  item_type        :string, not null
#  item_id          :integer, not null
#  quantity         :integer, not null
#  unit_price       :decimal, not null
#  total_amount     :decimal, not null
#  details          :string
#  created_at       :datetime, not null
#
# Indexes:
#  transactions_created_at_index (created_at)
#  transactions_transaction_type_index (transaction_type)
#  transactions_market_id_index (market_id)
#  transactions_player_id_index (player_id)
#
