class List < ActiveRecord::Base
 
  has_many :points
  
  scope :standard, where(['is_standard = ?', true])
  
end