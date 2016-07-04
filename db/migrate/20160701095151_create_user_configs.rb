class CreateUserConfigs < ActiveRecord::Migration
  def change
    create_table :user_configs do |t|
      t.integer :user_id
      t.boolean :remind_already_mastering, default: false
    end
  end
end
