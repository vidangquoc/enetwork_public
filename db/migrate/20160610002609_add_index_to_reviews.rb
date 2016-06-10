class AddIndexToReviews < ActiveRecord::Migration
  def change
    add_index :reviews, [:user_id, :point_id, :is_active]
  end
end
