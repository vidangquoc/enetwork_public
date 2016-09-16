class CreateUserUiActions < ActiveRecord::Migration
  def change
    create_table :user_ui_actions do |t|
      t.integer :user_id
      t.string :action
      t.text :action_data
      t.bigint :action_time
    end
  end
end
