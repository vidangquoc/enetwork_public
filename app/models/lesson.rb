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
  
end
