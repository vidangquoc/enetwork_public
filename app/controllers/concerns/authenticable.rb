module Authenticable

  def sign_in(user)
    auth_token = user.create_authentication_token 
    @current_user = user
    auth_token
  end
  
  def signed_in?
    !current_user.nil?
  end
  
  def sign_out(auth_token)
    @current_user.destroy_authentication_token(auth_token) if @current_user.present?
    @current_user = nil
  end
  
  def current_user
    
    @current_user ||= begin
    
      user_id = request.headers['AUTH_USER_ID'].to_i
      
      if user_id.present?
        
        user = User.find_by id: user_id
        
        if user.present?
          
          if user.has_encrypted_authentication_token?(request.headers['AUTH_TOKEN'])
            user
          end
          
        end
        
      end
      
    end
    
  end
  
  def authenticate
    render json: {message: "Not authenticated!"}, status: :unauthorized if current_user.nil?
  end
  
end