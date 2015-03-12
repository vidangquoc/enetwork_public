class AddMasterLessonIdToLessons < ActiveRecord::Migration
  def change
    add_column :lessons, :master_lesson_id, :integer
  end
end
