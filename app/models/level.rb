class Level < ActiveRecord::Base
    
  validates :name, {
    :presence => true    
  }
  
  validates :number, {
    :presence => true,
    :numericality =>  { :only_integer => true, :greater_than => 0},
    :uniqueness => {:case_sensitive => false}
  }  
  
end
