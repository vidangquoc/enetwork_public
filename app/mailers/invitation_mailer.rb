class InvitationMailer < ApplicationMailer
  
  def invite(sender, email)
    @sender = sender
    @url = new_user_url
    mail to: email, subject: "#{sender.email} muốn cùng bạn thi đua trên encake.com"
  end
  
end
