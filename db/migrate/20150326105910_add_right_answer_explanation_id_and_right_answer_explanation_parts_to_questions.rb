class AddRightAnswerExplanationIdAndRightAnswerExplanationPartsToQuestions < ActiveRecord::Migration
  def change
    remove_column :questions, :right_answer_explanation
    add_column :questions, :right_answer_explanation_id, :integer
    add_column :questions, :right_answer_explanation_parts, :string
  end
end
