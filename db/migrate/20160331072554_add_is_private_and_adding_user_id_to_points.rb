class AddIsPrivateAndAddingUserIdToPoints < ActiveRecord::Migration
  def change
    add_column :points, :is_private, :boolean, default: false
    add_column :points, :adding_user_id, :integer
  end
end
