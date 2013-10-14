class Lesson < ActiveRecord::Base 
  
  validates :name, {
    :presence => true    
  }
  
  validates :content, {
    :presence => true    
  }
  
  validates :level_id, {
    :presence => true    
  }
  
  belongs_to :level
  has_many :points
  has_many :questions, :through => :points
  
  acts_as_list scope: :level
  
  def next
    
    next_lesson = self.lower_item
    
    if next_lesson.nil?
      
      next_level = self.level.next
      
      next_lesson =  next_level.lessons.order('position ASC').first if !next_level.nil?
      
    end
    
    next_lesson      
    
  end
  
end
