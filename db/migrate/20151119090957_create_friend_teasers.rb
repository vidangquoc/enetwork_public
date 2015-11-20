class CreateFriendTeasers < ActiveRecord::Migration
  def change
    create_table :friend_teasers do |t|
      t.string :teasing_phase
      t.boolean :is_active
      t.integer :selected_times
    end
  end
end
