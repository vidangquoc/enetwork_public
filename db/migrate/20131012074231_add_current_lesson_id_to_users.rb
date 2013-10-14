class AddCurrentLessonIdToUsers < ActiveRecord::Migration
  def change
    add_column :users, :current_lesson_id, :integer
  end
end
