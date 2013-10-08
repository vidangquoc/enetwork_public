class AddRemindedTimesToUserPoints < ActiveRecord::Migration
  def change
    add_column :user_points, :reminded_times, :integer, :default => 0
  end
end
