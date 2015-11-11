class MailPreview < MailView
  def point_reiviewed_notify
    notification = Notification.new(from_user_id: User.first.id, to_user_id: User.second.id)
    notification.data[:score_change] = 5
    PointReviewedMailer.notify(notification)
  end
  def overcome_friend_notify
    notification = Notification.new(from_user_id: User.first.id, to_user_id: User.second.id)
    OvercomeFriendMailer.notify(notification)
  end
  def finish_lesson_notify
    notification = Notification.new(from_user_id: User.first.id, to_user_id: User.second.id)
    notification.data = {score_added: 15, lesson_id: [1,2]}
    FinishLessonMailer.notify(notification)
  end
  def reach_new_level_notify
    notification = Notification.new(from_user_id: User.first.id, to_user_id: User.second.id)
    notification.data = {new_level_id: 2}
    ReachNewLevelMailer.notify(notification)
  end
end