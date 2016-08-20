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
    
  end
  
end
