class AddGrammarPointIdToExamples < ActiveRecord::Migration
  def change
    add_column :examples, :grammar_point_id, :integer
  end
end
