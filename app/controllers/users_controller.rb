class UsersController < ApplicationController
  
  skip_before_filter :authenticate, :only => [:new, :create, :confirm_registration]    

  # GET /users/new
  def new
    @user = User.new  
  end

  # POST /users
  def create
    
    @user = User.new(user_params)

    #respond_to do |format|
      if @user.save        
        UserMailer.confirm_registration(@user).deliver
        redirect_to remind_confirmation_path
        #format.js { render json: {status: 'ok', redirect_to: remind_confirmation_path} }
      else 
        #error = @user.first_error [:email, :nickname, :password, :password_confirmation, :gender]        
        #format.js { render json: {status: 'error', error: error} }
        flash_error @user.first_error([:email, :password, :gender])
        render 'new'
      end
    #end
    
  end
  
  def confirm_registration
    @user = User.find_by_email params[:email]    
    if not @user.nil?
      @user.confirm_registration params[:confirmation_hash]
      if @user.is_status_active?
        sign_in @user
      end
    else
      #TODO: tell user email not existed
    end
    redirect_to root_path
       
  end
  
  def basic_information  
  end
  
  def update_basic_information    
    if current_user.update_attributes(user_update_params)      
      flash_update_successfully
      redirect_to basic_information_path
    else     
      flash_error current_user.first_error([:last_name, :first_name, :nickname, :password, :password_confirmation, :gender])
      render 'basic_information'
    end
    
  end

  private
  
  def user_params
    params.require(:user).permit(:email, :nickname, :password, :password_confirmation, :gender, :avatar)
  end
  
  def user_update_params
    params.require(:user).permit(:first_name, :middle_name, :last_name, :nickname, :password, :password_confirmation, :gender, :avatar)
  end
  
  def flash_update_successfully
    flash[:info] = wrap_message_with_tag(t('users.basic_information.update_success'), 'span', 'update_basic_information_success')
  end
  
  def flash_error(error)    
    flash.now[:error] = wrap_message_with_tag(error.message, 'span', "#{error.on_attribute}_#{error.type}_error")
  end
  
end
