module SpaceTraders
  module Models
    class PlayerQuest < Sequel::Model
      include BaseMethods
      VALID_STATUSES = %w[active completed failed].freeze

      many_to_one :player
      many_to_one :quest

      def validate
        super
        validates_presence [:player_id, :quest_id, :status, :accepted_at]
        validates_includes VALID_STATUSES, :status
      end

      # Status checks
      def active?
        status == "active"
      end

      def completed?
        status == "completed"
      end

      def failed?
        status == "failed"
      end

      # Parse progress JSON
      def parsed_progress
        progress ? Oj.load(progress) : {}
      rescue Oj::ParseError
        {}
      end

      # Set progress as JSON
      def set_progress(prog)
        self.progress = Oj.dump(prog)
      end

      # Complete quest
      def complete!
        update(status: "completed", completed_at: Time.now)
      end

      # Fail quest
      def fail!
        update(status: "failed")
      end
    end
  end
end

# == Schema Information
#
# Table name: player_quests
#
#  id           :integer, primary key, not null
#  player_id    :integer, not null
#  quest_id     :integer, not null
#  status       :string, not null, default: 'active'
#  progress     :string
#  accepted_at  :datetime, not null
#  completed_at :datetime
#  created_at   :datetime, not null
#  updated_at   :datetime, not null
#
# Indexes:
#  unique_player_quest UNIQUE (player_id, quest_id)
#  player_quests_status_index (status)
#  player_quests_quest_id_index (quest_id)
#  player_quests_player_id_index (player_id)
#
