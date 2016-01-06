class AddPlatformToPushNotifications < ActiveRecord::Migration
  def change
    add_column :push_notifications, :platform, :string
  end
end
