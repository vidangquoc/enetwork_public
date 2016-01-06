class AddPlatformToDeviceKeys < ActiveRecord::Migration
  def change
    add_column :device_keys, :platform, :string
  end
end
