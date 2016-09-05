module Api;module V1000

  class SessionsController < BaseController
    
    skip_before_filter :authenticate, :only => [:create]
    
    def create
      
      email = params[:user][:email]
      password = params[:user][:password]
      
      if email.blank? or password.blank?
        user=User.new
        user.errors.add :base, :signin_email_and_password_required
        render json: {message: user.errors[:base].first}, status: :unprocessable_entity
        return
      end
      
      user = User.authenticate(email,password)
      
      if user.nil?
        user = User.authenticate_by_recovering_password(email, password)
      end
  
      if !user.nil?
        
        if not user.is_status?(:active)
          user.activate
        end
        
        auth_token = sign_in(user)
        
        render json: {user: user, auth_token: auth_token}, status: :ok
        
      else
        user=User.new
        user.errors.add :base, :signin_invalid
        render json: {message: user.errors[:base].first}, status: :unprocessable_entity
      end
      
    end
    
    def destroy
      token = params[:id]
      sign_out(token)
      head 204
    end
      
  end

end;end