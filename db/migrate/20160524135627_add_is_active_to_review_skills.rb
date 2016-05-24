class AddIsActiveToReviewSkills < ActiveRecord::Migration
  def change
    add_column :review_skills, :is_active, :boolean, default: true
  end
end
