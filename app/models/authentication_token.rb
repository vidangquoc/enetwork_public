class AuthenticationToken < ActiveRecord::Base
  
  belongs_to :user
  
  validates :user_id, {
    :presence => true    
  }
  
  validates :token, {
    :presence => true,
    :uniqueness => true
  }
  
  validates :user_type, {
    :presence => true,
    :inclusion => {:in => ["anonymous", "active", "just_registered"]}
  }
  
end