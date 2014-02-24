class UserMailer < ActionMailer::Base
  default from: CONSTANTS['system_email']
  
  def confirm_registration(user)
    @user = user
    @confirm_url = "#{confirm_registration_url}?email=#{CGI.escape(@user.email)}&confirmation_hash=#{CGI.escape(@user.confirmation_hash)}"
    mail to: @user.email, subject: "Tài khoản mới của bạn trên hocthuoclongtienganh.com"
  end
  
end
