class SessionsController < ApplicationController
  include SessionsHelper
  
  skip_before_filter :authenticate, :only => [:new, :create, :create_new]
  
  def create_new
    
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
  
  def create
      
    user = User.authenticate(params[:signin][:username],params[:signin][:password])
          
    if !user.nil?        
      if user.is_status_active?
        sign_in user                  
      else
        user.errors.add :base, :not_activated
      end      
    else        
      user=User.new
      user.errors.add :base, :signin_invalid                                    
    end
    
    respond_to do |format|
      
      if not user.errors[:base].any?   
        format.js { render :json => {status:'ok', redirect_to: root_path} }
        format.html{ redirect_to root_path }
      else        
        format.js do          
          render :json => { status:'invalid', error: user.first_error([:base]) }
        end        
        format.html do          
          flash.now[:error] = alert_error(user.first_error([:base]))
          render 'new'
        end
      end                 
      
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
