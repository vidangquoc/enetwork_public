class RenamePronounciationToPronunciation < ActiveRecord::Migration
  def change
    rename_column :points, :pronounciation, :pronunciation
  end
end
