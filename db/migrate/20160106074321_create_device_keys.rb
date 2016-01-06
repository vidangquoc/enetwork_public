class CreateDeviceKeys < ActiveRecord::Migration
  def change
    create_table :device_keys do |t|
      t.integer :user_id
      t.string :key

      t.timestamps
    end
  end
end
