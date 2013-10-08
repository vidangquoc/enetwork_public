class UsersController < ApplicationController
  
  skip_before_filter :authenticate, :only => [:create, :confirm_registration]
    
  # GET /users/1
  # GET /users/1.json
  #def show
  #  @user = User.find(params[:id])
  #
  #  respond_to do |format|
  #    format.html # show.html.erb
  #    format.json { render json: @user }
  #  end
  #end

  # GET /users/new
  # GET /users/new.json
  #def new
  #  @user = User.new
  #
  #  respond_to do |format|
  #    format.html # new.html.erb
  #    format.json { render json: @user }
  #  end
  #end

  # GET /users/1/edit
  #def edit
  #  @user = User.find(params[:id])
  #end

  # POST /users
  # POST /users.json
  def create
    
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        #format.html { redirect_to remind_confirmation_path, notice: 'User was successfully created.' }
        UserMailer.confirm_registration(@user).deliver
        format.js { render json: {status: 'ok', redirect_to: remind_confirmation_path} }
      else        
        #format.html { render controller: "pages", :action => "home" }
        error = @user.first_error [:email, :nickname, :password, :password_confirmation, :gender]        
        format.js { render json: {status: 'error', error: error} }
      end
    end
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

  # PUT /users/1
  # PUT /users/1.json
  #def update
  #  @user = User.find(params[:id])
  #
  #  respond_to do |format|
  #    if @user.update_attributes(params[:user])
  #      format.html { redirect_to @user, notice: 'User was successfully updated.' }
  #      format.json { head :no_content }
  #    else
  #      format.html { render action: "edit" }
  #      format.json { render json: @user.errors, status: :unprocessable_entity }
  #    end
  #  end
  #end

  private
  
  def user_params
    params.require(:user).permit(:email, :nickname, :password, :password_confirmation, :gender)
  end
  
end
