class CreateReviewSkills < ActiveRecord::Migration
  def change
    create_table :review_skills do |t|
      t.integer :review_id
      t.integer :skill, limit: 1
      t.integer :reviewed_times, limit: 2, default: 0
      t.integer :effectively_reviewed_times, limit: 2, default: 0
      t.integer :reminded_times, limit: 2, default: 0
      t.date :review_due_date
      t.date :last_reviewed_date
    end
  end
end
