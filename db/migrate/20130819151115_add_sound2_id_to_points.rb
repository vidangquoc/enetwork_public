class AddSound2IdToPoints < ActiveRecord::Migration
  def change
    add_column :points, :sound2_id, :integer
    add_column :points, :sound_verified, :boolean, :default => true
  end
end
