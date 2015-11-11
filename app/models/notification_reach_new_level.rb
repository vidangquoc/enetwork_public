class NotificationReachNewLevel < Notification
  def process
    ReachNewLevelMailer.delay.notify(self)
    super
  end
end