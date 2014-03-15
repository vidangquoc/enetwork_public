class GrammarPoint < ActiveRecord::Base
  
  validates :lesson_id, presence: true
  
  validates :content, presence: true
  
  belongs_to :lesson
  
  has_many :examples
  
end
