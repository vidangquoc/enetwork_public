class AddIsMasteredToReviewSkills < ActiveRecord::Migration
  def change
    add_column :review_skills, :is_mastered, :boolean, default: false
  end
end
