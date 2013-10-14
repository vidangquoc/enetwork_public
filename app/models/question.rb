class Question < ActiveRecord::Base 
  
  validates :content, {
    :presence => true    
  }
   
  validates :point_id, {
    :presence => true    
  }
  
  belongs_to :point
  has_many :answers
  belongs_to :right_answer, :class_name=>'Answer', :foreign_key=>'right_answer_id'
  
  after_update :right_answer_changed
  after_destroy :tell_parent_point_to_update_validity
  
  def self.for_test(user)
    
    number_of_questions = CONSTANTS['questions_for_test']['total']
    
    percent_from_current_level = percent_of_test_questions_from_current_level(user)    
    
    ids_from_current_level = user.current_questions.select('questions.id').map(&:id).sample( number_of_questions*percent_from_current_level/100 )
    
    ids_from_previous_levels =   user.previous_questions.select('questions.id').map(&:id).sample( number_of_questions*(100 - percent_from_current_level)/100 )
    
    question_ids = ids_from_current_level + ids_from_previous_levels
    
    where(['id IN (?)', question_ids])
    
  end
  
  def self.for_lesson_test(lesson)      
    
    number_of_questions = CONSTANTS['max_questions_for_lesson_test']
    
    points = Point.select("id").includes(:questions).where(["lesson_id = ?", lesson.id]).sample(number_of_questions)
       
    question_ids = points.map do |point|
      question = point.questions.select{|question| question.is_valid }.sample
      question.nil? ? nil : question.id
    end
       
    where(['id IN (?)', question_ids.compact])
    
  end
  
  def random_wrong_answer
    answers.select {|answer| answer.id != right_answer_id }.sample
  end
  
  def update_validity
    
    if right_answer
      
      update_column :is_valid, true #skip callbacks
      
    else
      
      update_column :is_valid, false #skip callbacks
      
    end
    
    point.update_validity if point
    
  end  
  
  private
  
  def self.percent_of_test_questions_from_current_level(user)       
    
    case user.level.number
      
    when 1
            100  
    when 2
            50
    else
            CONSTANTS['questions_for_test']['percent_from_current_level']
    end
    
  end
  
  def tell_parent_point_to_update_validity
    
    point.update_validity if point
    
  end
  
  def right_answer_changed
    
    update_validity if right_answer_id_changed?
  
  end 
  
end
