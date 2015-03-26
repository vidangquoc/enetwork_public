class CreateRightAnswerExplanations < ActiveRecord::Migration
  def change
    create_table :right_answer_explanations do |t|
      t.integer :lesson_id
      t.string :explanation
    end
  end
end
