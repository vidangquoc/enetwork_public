class AddQuestionTypeQuestions < ActiveRecord::Migration
  def change
    add_column :questions, :question_type, :string,  default: 'choosing'
  end
end
