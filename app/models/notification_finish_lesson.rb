class NotificationFinishLesson < Notification
  def process
    FinishLessonMailer.delay.notify(self)
    super
  end
end