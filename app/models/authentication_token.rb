class AuthenticationToken < ActiveRecord::Base
  
  belongs_to :user
  
  validates :user_id, {
    :presence => true    
  }
  
  validates :token, {
    :presence => true,
    :uniqueness => true
  }
  
end

class << AuthenticationToken
  
  def create_for_user(user_id)
    
    created = false
    token = 0
    
    while ! created
      
      token = rand(1000-0000-0000-000)
      created = create({user_id: user_id, token: token})
      
    end
    
    token
    
  end
  
end