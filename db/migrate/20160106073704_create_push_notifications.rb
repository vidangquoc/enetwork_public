class CreatePushNotifications < ActiveRecord::Migration
  def change
    create_table :push_notifications do |t|
      t.integer :to_user_id
      t.string :message
      t.boolean :sent, default: false

      t.timestamps
    end
  end
end
