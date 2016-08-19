class CreateAuthenticationTokens < ActiveRecord::Migration
  
  def change
    
    create_table :authentication_tokens do |t|
      t.integer :user_id
      t.integer :token, limit: 8
      t.datetime :updated_at
    end
    
    add_index :authentication_tokens, :token
    
  end
  
end
