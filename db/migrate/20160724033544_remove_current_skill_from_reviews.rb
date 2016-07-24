class RemoveCurrentSkillFromReviews < ActiveRecord::Migration
  def change
    remove_column :reviews, :current_skill
  end
end
