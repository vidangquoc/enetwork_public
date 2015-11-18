class CreateUserActions < ActiveRecord::Migration
  def change
    create_table :user_actions do |t|
      t.integer :user_id
      t.text :data
      t.boolean :is_processed
      t.string :type
    end
  end
end
