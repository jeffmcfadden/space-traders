class RenameStartTickToStartTimeInRoutes < ActiveRecord::Migration[8.1]
  def change
    rename_column :routes, :start_tick, :start_time
  end
end
