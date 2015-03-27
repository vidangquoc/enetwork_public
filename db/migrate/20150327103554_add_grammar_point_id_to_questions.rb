class AddGrammarPointIdToQuestions < ActiveRecord::Migration
  def change
    add_column :questions, :grammar_point_id, :integer
  end
end
