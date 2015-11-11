class NotificationPointReviewed < Notification
  def process
    PointReviewedMailer.delay.notify(self)
    super
  end
end