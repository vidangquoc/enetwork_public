class Category < ActiveRecord::Base
  
  has_many :points
  
  acts_as_list
  
  validates :name, {
    :presence => true
  }  
  
end