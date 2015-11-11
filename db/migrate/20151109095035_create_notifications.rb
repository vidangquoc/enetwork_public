class CreateNotifications < ActiveRecord::Migration
  def change
    create_table :notifications do |t|
      t.string :type
      t.integer :from_user_id
      t.integer :to_user_id
      t.boolean :is_processed, default: false
      t.text :data
      t.datetime :defer_until
      t.timestamps
    end
  end
end
