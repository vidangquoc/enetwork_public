class AddHighestScoreToLevels < ActiveRecord::Migration
  def change
    add_column :levels, :highest_score, :integer, default: 0
    add_index :levels, :highest_score
  end
end
