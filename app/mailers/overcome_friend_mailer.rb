class OvercomeFriendMailer < ApplicationMailer
  def notify(notification)
    Log.debug notification.data.inspect
    @to_user = notification.to_user
    @from_user = notification.from_user
    @score_diff = notification.data.fetch(:score_diff)
    mail to: @to_user.email, subject: "#{@from_user.first_name} đã vượt qua bạn"
  end
end