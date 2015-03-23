class AddRightAnswerExplanationToQuestions < ActiveRecord::Migration
  def change
    add_column :questions, :right_answer_explanation, :string
  end
end
