class CreateUsers < ActiveRecord::Migration
  def change
    create_table :users do |t|
      t.string :first_name
      t.string :middle_name
      t.string :last_name      
      t.string :email
      t.string :nickname
      t.string :hashed_password
      t.string :salt
      t.date :birthday
      t.string :gender
      t.integer :status, :default => 0
      t.string :confirmation_hash
      t.timestamps
    end
    
    add_index :users, :email
    add_index :users, :nickname
    
  end
end
