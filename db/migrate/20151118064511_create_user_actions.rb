class CreateUserActions < ActiveRecord::Migration
  def change
    create_table :user_actions do |t|
      t.integer :user_id
      t.string :type
      t.text :data
      t.datetime :created_at
    end
  end
end
