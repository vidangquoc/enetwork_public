class AddSoundIdToExamples < ActiveRecord::Migration
  def change
    add_column :examples, :sound_id, :integer
  end
end
