class AddViewAndDeviceToUserUiActions < ActiveRecord::Migration
  def change
    add_column :user_ui_actions, :view, :string
    add_column :user_ui_actions, :device, :string
  end
end
