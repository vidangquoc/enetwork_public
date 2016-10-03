class AuthenticationToken < ActiveRecord::Base
  
  self.primary_key = 'token'
  
  belongs_to :user
  
  validates :token, {
    :presence => true,
    :uniqueness => true
  }
  
  validates :user_type, {
    :presence => true,
    :inclusion => {:in => ["anonymous", "active", "just_registered"]}
  }

end

class << AuthenticationToken
  
  def create_for_user(user, params = {})
    
    created = false
    token = 0
    user_type = user.new_record? ? 'anonymous' : 'active'
    
    while ! created
      
      token = rand(1000-0000-0000-000)
      auth = AuthenticationToken.new({user: user, user_type: user_type, token: token}.merge(params))
      
      if auth.valid?
        created = auth.save!
      end
      
    end
    
    encrypt(token)
    
  end
  
  def find_active(user_id, encrypted_token)
    find_by(user_id: user_id, token: decrypt(encrypted_token), is_active: true)
  end
  
  def deactivate(use_id, encrypted_token)
    token = find_active(use_id, encrypted_token)
    token.update_attribute :is_active, false if token
  end
  
  private
  
  def encrypt(token)
    Base64.encode64(token.to_s)
  end
  
  def decrypt(encrypted_token)
    (Base64.decode64(encrypted_token)).to_i
  end
  
end
