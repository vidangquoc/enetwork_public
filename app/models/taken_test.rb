class TakenTest < ActiveRecord::Base    
  
  belongs_to :user  
  belongs_to :lesson
  
  has_many :items, :class_name => 'TakenTestItem'
  has_many :questions, through: :items  
  
  accepts_nested_attributes_for :items
  
  def items_from_questions(questions)
    built_items = []
    questions.each do |question|      
      built_items.push( TakenTestItem.new taken_test_id: self.id, question_id: question.id )
    end
    TakenTestItem.import built_items
  end
  
  def passed?
    if(is_passed.nil?)      
      update_attribute(:is_passed, check_if_passed?)
    end
    is_passed?
  end
  
  def allowed_time
    self.items.size * CONSTANTS['allowed_time_per_question'] 
  end
  
  def correctness_percentage
    ((number_of_right_answers.fdiv items.size)*100).round
  end
  
  private
  
  def number_of_right_answers    
    num = 0
    items.includes(:chosen_answer).includes(:question => :answers).each do |item|
      num = num + 1 if item.right?
    end
    num
  end
  
  def check_if_passed?
    correctness_percentage >= CONSTANTS['lesson_test_passing_percent']      
  end
  
end
