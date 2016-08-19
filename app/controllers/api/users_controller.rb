module Api
    
  class UsersController < BaseController
    
    skip_before_filter :authenticate, :only => [:create, :confirm_registration, :recover_password]
    
    def show
      render json: User.find(params[:id])
    end
    
    def create
  
      @user = User.new(user_params)
      
      @user.password = User.generate_password
      
      if @user.save
        UserMailer.confirm_registration(@user).deliver
        render json: {}
      else     
        render json: @user.first_error([:last_name, :first_name, :email, :password, :gender, :avatar]), status: :unprocessable_entity 
      end    
      
      
    end  
      
    def update_profile
      if current_user.update_attributes(user_update_params)      
        render json: {current_user: current_user.reload, message: t('users.basic_information.update_success')}
      else     
        render json: {message: current_user.first_error([:last_name, :first_name, :nickname, :password, :password_confirmation, :gender, :avatar]).message}, status: :unprocessable_entity
      end
    end
    
    #def upload_image_of_beloved
    #  if request.patch? or request.put?     
    #    if current_user.update_attributes(image_of_beloved_params)
    #      render json: {image_url: current_user.image_of_beloved.url}
    #    else     
    #      render json: current_user.errors, status: :unprocessable_entity
    #    end
    #  end
    #end
    
    def recover_password
      
      if params[:email].blank?
        render json: {message: t('users.recover_password.email_required')}, status: :unprocessable_entity and return
      end
      
      user = User.find_by email: params[:email]
      
      if user.nil?
        render json: {message: t('users.recover_password.non_existing_account')}, status: :unprocessable_entity
      else
        recovering_password = User.generate_password
        user.set_recovering_password(recovering_password)
        UserMailer.recover_password(user).deliver
        render json: {}
      end
      
    end
    
    #def upload_and_crop_image_of_beloved
    #  if request.patch? or request.put?     
    #    current_user.image_of_beloved_cropping_data = image_of_beloved_params[:image_of_beloved_cropping_data]
    #    current_user.attributes = image_of_beloved_params     
    #    if current_user.save(context: :image_of_beloved_uploader)
    #      render json: {image_url: current_user.image_of_beloved.url}
    #    else     
    #      render json: current_user.errors, status: :unprocessable_entity
    #    end
    #  end
    #end
    
    #def crop_image_of_beloved
    #  current_user.attributes = image_of_beloved_cropping_params
    #  if current_user.valid?(:image_of_beloved_uploader)
    #    current_user.image_of_beloved.recreate_versions!
    #    current_user.save
    #    render json: {image_url: current_user.image_of_beloved.url}
    #  else
    #    render json: current_user.errors, status: :unprocessable_entity
    #  end
    #end
    
    def friends
      render json: current_user.top_friends(10)
    end
    
    def add_point_to_bag
      Point.add_point_for_user(params[:point_id], current_user.id)
      render json: {}
    end
    
    def remove_point_from_bag
      review = current_user.reviews.find_by(point_id: params[:point_id])
      if ! review.nil?
        review.update_attribute :is_active, false 
        render json: {}
      end
    end
    
    private
    
    def user_params
      params.require(:user).permit(:first_name, :middle_name, :last_name, :email, :password, :password_confirmation, :gender, :avatar)
    end
    
    def user_update_params
      params.require(:user).permit(:first_name, :middle_name, :last_name, :password, :password_confirmation, :gender, :avatar)
    end
      
    #def image_of_beloved_params
    #  params.require(:user).permit(:relationship_to_beloved, :image_of_beloved, :image_of_beloved_cropping_data => [:x, :y, :width, :height])
    #end
    
    #def image_of_beloved_cropping_params
    #  params.require(:user).permit(:relationship_to_beloved, :image_of_beloved_cropping_data => [:x, :y, :width, :height])
    #end
    
  end
  
end
