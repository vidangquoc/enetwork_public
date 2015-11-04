class RenameLessonLevelIdToSyllabusId < ActiveRecord::Migration
  def change
    rename_column :lessons, :level_id, :syllabus_id
  end
end
