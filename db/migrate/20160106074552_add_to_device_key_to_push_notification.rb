class AddToDeviceKeyToPushNotification < ActiveRecord::Migration
  def change
    add_column :push_notifications, :to_device_key, :string
  end
end
