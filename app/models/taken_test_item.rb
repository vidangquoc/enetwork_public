class TakenTestItem < ActiveRecord::Base 
  
  belongs_to :test, :class_name => 'TakenTest', :foreign_key => 'taken_test_id'
  belongs_to :question
  belongs_to :chosen_answer, :class_name => 'Answer', :foreign_key => 'chosen_answer_id'
  
  def right?    
    ! chosen_answer.nil? && chosen_answer.id == question.right_answer.id 
  end
  
end