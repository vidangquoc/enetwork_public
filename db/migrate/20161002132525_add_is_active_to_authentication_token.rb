class AddIsActiveToAuthenticationToken < ActiveRecord::Migration
  def change
    add_column :authentication_tokens, :is_active, :boolean, default: true
  end
end
