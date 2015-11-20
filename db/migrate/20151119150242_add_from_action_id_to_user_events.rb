class AddFromActionIdToUserEvents < ActiveRecord::Migration
  def change
    add_column :user_events, :from_action_id, :integer
  end
end
