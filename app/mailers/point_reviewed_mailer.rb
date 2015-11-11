class PointReviewedMailer < ApplicationMailer
  def notify(notification)
    @to_user = notification.to_user
    @from_user = notification.from_user
    @score_change = notification.data[:score_change]
    mail to: @to_user.email, subject: "#{@from_user.first_name} đang ôn tập trên #{Constants.domain}"
  end
end