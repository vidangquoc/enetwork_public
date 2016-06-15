class AddUpdatedAtToGrammarPoint < ActiveRecord::Migration
  def change
    add_column :grammar_points, :updated_at, :datetime
  end
end
