class Question < ActiveRecord::Base 
  
  TYPES =  {
    choosing: "Choosing",
    filling_in: "Filling In",
    filling_in_right_form: "Filling In Right Form"
  }
  
  validates :content, {
    :presence => true    
  }
   
  validates :point_id, {
    :presence => true    
  }
  
  validates :question_type, {
    :presence => true,
    :inclusion => {:in => TYPES.keys.map(&:to_s)}
  }
  
  validates :answer, {
    :presence => true, if: ->{ question_type == 'filling_in' || question_type == 'filling_in_right_form'}
  }
  
  validate :validate_content
  
  belongs_to :point
  has_many :answers
  belongs_to :right_answer, :class_name=>'Answer', :foreign_key=>'right_answer_id'
  belongs_to :right_answer_explanation
  belongs_to :grammar_point
  
  accepts_nested_attributes_for :answers
  
  after_create :update_validity
  after_update :check_validity
  after_destroy :tell_parent_point_to_update_validity
  
  def self.for_lesson_test(lesson)      
    
    number_of_questions = Constants.max_questions_for_lesson_test
    
    points = Point.select("id").includes(:questions).where(["lesson_id = ?", lesson.id]).sample(number_of_questions)
       
    question_ids = points.map do |point|
      valid_question = point.questions.select{|question| question.is_valid }.sample
      valid_question.nil? ? nil : valid_question.id
    end
       
    where(['id IN (?)', question_ids.compact])
    
  end
  
  def random_wrong_answer
    answers.select {|answer| answer.id != right_answer_id }.sample
  end
  
  def update_validity
    
    if (question_type == 'choosing' && right_answer) || question_type == 'filling_in' || question_type == 'filling_in_right_form'
      
      update_column :is_valid, true #skip callbacks
      
    else
      
      update_column :is_valid, false #skip callbacks
      
    end
    
    point.update_validity if point
    
  end
  
  def explain_right_answer
    right_answer_explanation.nil? ? right_answer_explanation_parts : compose_right_answer_explanation
  end
  
  private
  
  def compose_right_answer_explanation
    explanation = right_answer_explanation.explanation.dup
    right_answer_explanation_parts.split(';').each_with_index do |part, index|
      explanation.sub!("{#{index + 1}}", part.strip)
    end
    explanation
  end
  
  #def self.percent_of_test_questions_from_current_level(user)       
  #  
  #  case user.level.number
  #    
  #  when 1
  #          100  
  #  when 2
  #          50
  #  else
  #          Constants.questions_for_test.percent_from_current_level
  #  end
  #  
  #end
  
  def tell_parent_point_to_update_validity
    
    point.update_validity if point
    
  end
  
  def check_validity
    
    update_validity if right_answer_id_changed? or question_type_changed?
  
  end

  def validate_content
    if question_type == 'filling_in' || question_type == 'filling_in_right_form'
      if self.content !~ /\{\.\.\.\}/
        errors.add(:content, 'Không tìm thấy chuỗi {...} trong nội dung câu hỏi')
      end
    end
  end
  
end
