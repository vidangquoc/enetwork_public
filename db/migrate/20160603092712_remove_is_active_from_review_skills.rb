class RemoveIsActiveFromReviewSkills < ActiveRecord::Migration
  def change
    remove_column :review_skills, :is_active, :boolean
  end
end
