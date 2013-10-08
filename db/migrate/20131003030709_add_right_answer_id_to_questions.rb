class AddRightAnswerIdToQuestions < ActiveRecord::Migration
  def change
    add_column :questions, :right_answer_id, :integer
  end
end
