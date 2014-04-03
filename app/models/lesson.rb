class Lesson < ActiveRecord::Base
  
  acts_as_paranoid
  auditable
    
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
  has_many :grammar_points
  has_many :points
  has_many :questions, :through => :points
  
  scope :active, -> { where ["active = ?", true] }
  scope :within_level, ->(level_id) { where ["level_id = ?", level_id] }
  scope :position_ascending, -> { order('position ASC') }
  scope :position_greater_than, ->(position) { where ["position > ?", position] }
  
  acts_as_list scope: :level
    
  def next_active
    
    next_active_lesson = Lesson.active.within_level(self.level_id).position_greater_than(self.position).position_ascending.first
    
    if next_active_lesson.nil?
      
      next_level = self.level.next
      
      next_active_lesson =  next_level.first_active_lesson if !next_level.nil?
      
    end
    
    next_active_lesson
    
  end  
  
end
