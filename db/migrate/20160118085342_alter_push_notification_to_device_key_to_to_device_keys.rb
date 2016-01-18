class AlterPushNotificationToDeviceKeyToToDeviceKeys < ActiveRecord::Migration
  def change
    rename_column :push_notifications, :to_device_key, :to_device_keys
    change_column :push_notifications, :to_device_keys, :text
  end
end
