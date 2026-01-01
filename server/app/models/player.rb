class Player < ApplicationRecord
  has_many :player_ships, dependent: :destroy

  validates :username, presence: true

  # @return [String] the player's name
  def name
    username
  end

  # @return [PlayerShip] the player's main ship
  def main_ship
    player_ships.first
  end

end

# == Schema Information
#
# Table name: players
#
#  id         :integer          not null, primary key
#  credits    :decimal(, )
#  username   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
