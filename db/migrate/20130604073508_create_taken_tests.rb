class CreateTakenTests < ActiveRecord::Migration
  def change
    create_table :taken_tests do |t|
      t.integer :user_id
      t.date :created_on     
    end
  end
end
