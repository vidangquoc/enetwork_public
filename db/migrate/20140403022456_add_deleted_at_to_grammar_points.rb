class AddDeletedAtToGrammarPoints < ActiveRecord::Migration
  def change
    add_column :grammar_points, :deleted_at, :datetime
    add_index :grammar_points, :deleted_at
  end
end
