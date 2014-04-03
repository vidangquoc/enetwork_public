class Category < ActiveRecord::Base
  
  acts_as_paranoid
  auditable
   
  acts_as_list
  
  has_many :points
    
  validates :name, {
    :presence => true
  }  
  
end