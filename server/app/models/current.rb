class Current < ActiveSupport::CurrentAttributes
  attribute :player

  def player=(player)
    super
  end
end