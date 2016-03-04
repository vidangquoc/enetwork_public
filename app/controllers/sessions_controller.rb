class SessionsController < ApplicationController
  include SessionsHelper
  
  skip_before_filter :authenticate, :only => [:create]
  
  def create
    
    if signed_in?
      render json: current_user
    else
      
      email = params[:user][:email]
      password = params[:user][:password]
      
      user = nil
      
      if not(email.blank? or password.blank?)
        
        user = User.authenticate(email,password)
        
        if user.nil? #check for recovering password
          #user = User.find_by email: email
          #user.activate_recovering_password() if !user.nil? && user.has_recovering_password?(password)
          user = User.authenticate_by_recovering_password(email, password)
        end              
        
      end
      
      if !user.nil?
        
        sign_in user
        
        if not user.is_status_active?
          user.activate          
        end
        
        render json: current_user
        
      else
        
        user=User.new
        user.errors.add :base, :signin_invalid
        render json: user.errors[:base], status: :unauthorized
        
      end
      
    end
    
  end
  
  def destroy
    sign_out
    render json: current_user
  end
  
  def clear_data
    session[params[:key]] = nil
    session[params[:key].to_sym] = nil
    render text: 'Cleared!'
  end

end
