class AddIpAddressToUserUiAction < ActiveRecord::Migration
  def change
    add_column :user_ui_actions, :ip_address, :string
  end
end
