class AddDeviceToAppLogs < ActiveRecord::Migration
  def change
    add_column :app_logs, :device, :text
  end
end
