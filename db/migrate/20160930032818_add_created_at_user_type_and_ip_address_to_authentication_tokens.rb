class AddCreatedAtUserTypeAndIpAddressToAuthenticationTokens < ActiveRecord::Migration
  def change
    add_column :authentication_tokens, :created_at, :datetime
    add_column :authentication_tokens, :user_type, :string
    add_column :authentication_tokens, :ip_address, :string
  end
end
