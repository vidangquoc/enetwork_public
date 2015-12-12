class SessionsController < ApplicationController
  include SessionsHelper
  
  skip_before_filter :authenticate, :only => [:create]
  
  def create
    
    if signed_in?
      render json: current_user
    else
      
      username = params[:user][:email]
      password = params[:user][:password]
      
      if not(username.blank? or password.blank?)
        
        user = User.authenticate(username,password)
      
        if !user.nil?
          if user.is_status_active?
            sign_in user
            render json: current_user and return
          else
            user.errors.add :base, :not_activated
            render json: user.errors[:base], status: :unauthorized and return
          end
          
        end
        
      end
      
      user=User.new
      user.errors.add :base, :signin_invalid
      render json: user.errors[:base], status: :unauthorized
      
    end
    
  end
  
  def destroy
    sign_out
    respond_to do |format|
      format.html{redirect_to root_path}
      format.json { render json: current_user}
    end
  end
  
  def clear_data
    session[params[:key]] = nil
    session[params[:key].to_sym] = nil
    render text: 'Cleared!'
  end

end
