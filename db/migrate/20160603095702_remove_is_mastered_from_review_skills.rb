class RemoveIsMasteredFromReviewSkills < ActiveRecord::Migration
  def change
    remove_column :review_skills, :is_mastered, :boolean
  end
end
