class ReviewSkill < ActiveRecord::Base
  
  SPACING_FACTORS = {
    spelling:     2,
    grammar:      2.5,
    translating:  3,
    speaking:     3.5,
    listening:    2.2
  }
    
  SKILLS = {
    spelling:     0,
    grammar:      10,
    translating:  20,
    speaking:     30,
    listening:    40
  }
  
  scope :due, ->{where ['review_due_date <= ?', Date.today]}
  
  scope :undue, ->{where ['review_due_date > ?', Date.today]}
  
  belongs_to :review
  
  def process_review(reminded_times)    
    effectively_reviewed_times_change = update_effectively_reviewed_times(reminded_times)    
    update_review_due_date
    randomize_review_due_date
    increase_reviewed_times
    update_last_reviewed_date
    update_reminded_times(reminded_times)
    effectively_reviewed_times_change
  end  
  
  def update_effectively_reviewed_times(reminded_times)
    
    old_effectively_reviewed_times = self.effectively_reviewed_times
    
    if last_reviewed_date.nil? || last_reviewed_date < Date.today
      
      if (reminded_times == 0 or reminded_times == 1)
        
        self.effectively_reviewed_times += 1
        
      elsif (reminded_times == 2)
        
        self.effectively_reviewed_times = 1 if self.effectively_reviewed_times == 0
        self.effectively_reviewed_times = 2 if self.effectively_reviewed_times > 2
        
      elsif (reminded_times >= 3)
          
        self.effectively_reviewed_times = 1
        
      end
      
    end
    
    score_change = if old_effectively_reviewed_times <= 10 && self.effectively_reviewed_times <=10
      self.effectively_reviewed_times - old_effectively_reviewed_times
    elsif old_effectively_reviewed_times > 10 && self.effectively_reviewed_times > 10
      0
    elsif old_effectively_reviewed_times <= 10 && self.effectively_reviewed_times > 10
      10 - old_effectively_reviewed_times
    elsif old_effectively_reviewed_times > 10 && self.effectively_reviewed_times <= 10
      self.effectively_reviewed_times - 10
    end      
    
    score_change
        
  end  
  
  def update_review_due_date()
    self.review_due_date = Date.today + spacing_factor**(effectively_reviewed_times + 1)
  end
  
  def randomize_review_due_date
    self.review_due_date += [-1, 0, 1].sample.days
    self.review_due_date = Date.tomorrow if self.review_due_date < Date.tomorrow
  end
  
  def increase_reviewed_times()
    self.reviewed_times += 1    
  end
  
  def update_last_reviewed_date()
    self.last_reviewed_date = Date.today    
  end   
  
  def update_reminded_times(reminded_times)
    self.reminded_times += reminded_times
  end
  
  private
  
  def spacing_factor
    skill_symbol = ReviewSkill::SKILLS.find{|key, value| value == self.skill}.first
    ReviewSkill::SPACING_FACTORS.fetch(skill_symbol)
  end
  
end

class << ReviewSkill
  
  def build_skills_for_review(review_id)
    ReviewSkill::SKILLS.values.map do |skill|
      build_skill(review_id, skill)
    end
  end
  
  def build_skill(review_id, skill)

    review_skill = ReviewSkill.new review_id: review_id, skill: skill
    review_skill.process_review(0)
    
    case skill
    when ReviewSkill::SKILLS[:spelling]
      review_skill.review_due_date = Date.today + 4
    when ReviewSkill::SKILLS[:grammar]
      review_skill.review_due_date = Date.today + 4
    when ReviewSkill::SKILLS[:translating]
      review_skill.review_due_date = Date.today + 4
    when ReviewSkill::SKILLS[:speaking]
      review_skill.review_due_date = Date.today + 4
    when ReviewSkill::SKILLS[:listening]
      review_skill.review_due_date = Date.today + 4
    end
    
    review_skill
    
  end
  
end
