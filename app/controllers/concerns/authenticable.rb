module Authenticable

  def sign_in(user)
    auth_token = AuthenticationToken.create_for_user(user.id)  
    @current_user = user
    auth_token
  end
  
  def signed_in?
    !current_user.nil?
  end
  
  def sign_out(user, auth_token)
    AuthenticationToken.where(user_id: user.id, token: auth_token).destroy_all
    @current_user = nil
  end
  
  def current_user
    @current_user ||= begin
      auth_token = AuthenticationToken.find_by token: request.headers['AUTH_TOKEN']
      auth_token.user if !auth_token.nil?
    end
  end
  
  def authenticate
    render json: {message: "Not authenticated!"}, status: :unauthorized if current_user.nil?
  end
  
end