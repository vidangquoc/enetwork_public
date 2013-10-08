class CreateInvitations < ActiveRecord::Migration
  def change
    create_table :invitations do |t|
      t.integer :sender_id      
      t.string :receiver_email      
      t.datetime :created_on
    end
    
    add_index :invitations, :sender_id
    
  end
end
