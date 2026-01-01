class ApplicationController < ActionController::API
  before_action :set_default_player

  def set_default_player
    # This is our dev/testing phase setup
    Current.player = Player.find_by(username: "jeff")
  end

end
