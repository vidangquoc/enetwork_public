class InvitationMailer < ActionMailer::Base
  default from: CONSTANTS['system_email']
  
  def invite(sender, email)
    @sender = sender
    @url = new_user_url
    mail to: email, subject: "#{sender.email} muốn cùng bạn thi đua trên hocthuoclongtienganh.com"
  end
  
end
