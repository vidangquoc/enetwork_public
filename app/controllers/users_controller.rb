class UsersController < ApplicationController
  
  skip_before_filter :authenticate, :only => [:new, :create, :create_one, :confirm_registration]    

  # GET /users/new
  def new
    @user = User.new  
  end

  # POST /users
  def create
    
    @user = User.new(user_params)
    
    if @user.save        
      UserMailer.confirm_registration(@user).deliver
      redirect_to remind_confirmation_path        
    else     
      flash_error @user.first_error([:last_name, :first_name, :email, :password, :gender, :avatar])
      render 'new'
    end    
    
    
  end
  
  def create_one
    
    @user = User.new(user_params)
    
    if @user.save
      UserMailer.delay.confirm_registration(@user)#.deliver
      render json: {}
    else     
      render json: @user.first_error([:last_name, :first_name, :email, :password, :gender, :avatar]), status: :unprocessable_entity 
    end    
    
    
  end
  
  def confirm_registration
    @user = User.find_by_email params[:email]
    if not @user.nil?
      if @user.confirm_registration params[:confirmation_hash]
        sign_in @user
        render json: {user:  @user.reload, message: t('confirm_registration.success')}
      else
        render json: {message: t('confirm_registration.invalid_confirmation_hash')}, status: :unprocessable_entity        
      end
    else
      render json: {message: t('confirm_registration.email_not_exist')}, status: :unprocessable_entity
    end
  end
  
  #def basic_information  
  #end
  
  #def update_basic_information    
  #  if current_user.update_attributes(user_update_params)      
  #    flash_update_successfully
  #    redirect_to basic_information_path
  #  else     
  #    flash_error current_user.first_error([:last_name, :first_name, :nickname, :password, :password_confirmation, :gender, :avatar])
  #    render 'basic_information'
  #  end
  #  
  #end
  
  def update_profile
    if current_user.update_attributes(user_update_params)      
      render json: {current_user: current_user.reload, message: t('users.basic_information.update_success')}
    else     
      render json: {message: current_user.first_error([:last_name, :first_name, :nickname, :password, :password_confirmation, :gender, :avatar]).message}, status: :unprocessable_entity
    end
  end
  
  def upload_image_of_beloved
    if request.patch? or request.put?     
      if current_user.update_attributes(image_of_beloved_params)
        render json: {image_url: current_user.image_of_beloved.url}
      else     
        render json: current_user.errors, status: :unprocessable_entity
      end
    end
  end
  
  def upload_and_crop_image_of_beloved
    if request.patch? or request.put?     
      current_user.image_of_beloved_cropping_data = image_of_beloved_params[:image_of_beloved_cropping_data]
      current_user.attributes = image_of_beloved_params     
      if current_user.save(context: :image_of_beloved_uploader)
        render json: {image_url: current_user.image_of_beloved.url}
      else     
        render json: current_user.errors, status: :unprocessable_entity
      end
    end
  end
  
  def crop_image_of_beloved
    current_user.attributes = image_of_beloved_cropping_params
    if current_user.valid?(:image_of_beloved_uploader)
      current_user.image_of_beloved.recreate_versions!
      current_user.save
      render json: {image_url: current_user.image_of_beloved.url}
    else
      render json: current_user.errors, status: :unprocessable_entity
    end
  end
  
  def friends
    render json: current_user.top_friends(10)
  end
  
  private
  
  def user_params
    params.require(:user).permit(:first_name, :middle_name, :last_name, :email, :nickname, :password, :password_confirmation, :gender, :avatar)
  end
  
  def user_update_params
    params.require(:user).permit(:first_name, :middle_name, :last_name, :nickname, :password, :password_confirmation, :gender, :avatar)
  end
  
  def flash_update_successfully
    flash[:info] = wrap_message_with_tag(t('users.basic_information.update_success'), 'span', 'update_basic_information_success')
  end
  
  def flash_error(error)
    elem_id = error.on_attribute == :avatar ? "avatar_error" : "#{error.on_attribute}_#{error.type}_error"
    flash.now[:error] = wrap_message_with_tag(error.message, 'span', elem_id )
  end
  
  def image_of_beloved_params
    params.require(:user).permit(:relationship_to_beloved, :image_of_beloved, :image_of_beloved_cropping_data => [:x, :y, :width, :height])
  end
  
  def image_of_beloved_cropping_params
    params.require(:user).permit(:relationship_to_beloved, :image_of_beloved_cropping_data => [:x, :y, :width, :height])
  end
  
end
