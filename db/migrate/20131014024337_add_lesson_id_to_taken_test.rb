class AddLessonIdToTakenTest < ActiveRecord::Migration
  def change
    add_column :taken_tests, :lesson_id, :integer
  end
end
