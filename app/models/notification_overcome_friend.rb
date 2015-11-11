class NotificationOvercomeFriend < Notification
  def process
    OvercomeFriendMailer.delay.notify(self)
    super
  end
end