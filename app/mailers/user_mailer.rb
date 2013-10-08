class UserMailer < ActionMailer::Base
  default from: CONSTANTS['system_email']
  
  def confirm_registration(user)
    @user = user
    mail to: @user.email
  end
  
end
