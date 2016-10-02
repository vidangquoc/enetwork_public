module Authenticable

  def sign_in(user, params = {})
    params[:user_type] = user.id.nil? ? 'anonymous' : 'active'
    params[:ip_address] = request.remote_ip
    auth_token = user.create_authentication_token(params)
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
      
      user_id = request.headers['HTTP_AUTH_USER_ID'] || request.headers['AUTH_USER_ID']
      
      auth_token  = (request.headers['HTTP_AUTH_TOKEN'] || request.headers['AUTH_TOKEN']).to_s
      
      if user_id.present?
        
        user = User.find_by id: user_id
        
        if user.present?
          
          token = user.find_auth_token(auth_token)
          
          if token
            token.update_attribute :updated_at, DateTime.now
            user
          end
          
        end
        
      else
        
        token = User.new.find_auth_token(auth_token)
          
        if !token.nil?
          token.update_attribute :updated_at, DateTime.now
        end
        
        nil

      end
      
    end
    
  end
  
  def authenticate
    render json: {message: "Not authenticated!"}, status: :unauthorized if current_user.nil?
  end
  
end