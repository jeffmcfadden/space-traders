module SpaceTraders
  module Models
    class Quest < Sequel::Model
      include BaseMethods
      VALID_TYPES = %w[delivery mining exploration].freeze

      one_to_many :player_quests

      def validate
        super
        validates_presence [:name, :quest_type, :credit_reward]
        validates_includes VALID_TYPES, :quest_type
        validates_min_value 0, :credit_reward
      end

      # Parse requirements JSON
      def parsed_requirements
        requirements ? Oj.load(requirements) : {}
      rescue Oj::ParseError
        {}
      end

      # Set requirements as JSON
      def set_requirements(reqs)
        self.requirements = Oj.dump(reqs)
      end

      # Parse item_rewards JSON
      def parsed_item_rewards
        item_rewards ? Oj.load(item_rewards) : []
      rescue Oj::ParseError
        []
      end

      # Set item_rewards as JSON
      def set_item_rewards(rewards)
        self.item_rewards = Oj.dump(rewards)
      end
    end
  end
end

# == Schema Information
#
# Table name: quests
#
#  id            :integer, primary key, not null
#  name          :string, not null
#  description   :string
#  quest_type    :string, not null
#  requirements  :string
#  credit_reward :decimal, not null
#  item_rewards  :string
#  repeatable    :boolean, default: 0
#  created_at    :datetime, not null
#  updated_at    :datetime, not null
#
# Indexes:
#  quests_quest_type_index (quest_type)
#
