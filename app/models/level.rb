class Level < ActiveRecord::Base
  
  acts_as_paranoid
  auditable
  
  has_many :lessons  
  has_many :questions, :through => :lessons
  has_many :taken_tests   
  
  validates :name, {
    :presence => true    
  }
  
  validates :number, {
    :presence => true,
    :numericality =>  { :only_integer => true, :greater_than => 0},
    :uniqueness => {:case_sensitive => false}
  }
  
  def next
    Level.where(['number > ?', self.number]).first
  end
  
  def first_active_lesson
    lessons.active.position_ascending.first
  end
  
end
