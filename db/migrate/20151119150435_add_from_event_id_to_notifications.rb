class AddFromEventIdToNotifications < ActiveRecord::Migration
  def change
    add_column :notifications, :from_event_id, :integer
  end
end
