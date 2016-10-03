class DropIdFromAuthenticationToken < ActiveRecord::Migration
  def change
    remove_column :authentication_tokens, :id
  end
end
