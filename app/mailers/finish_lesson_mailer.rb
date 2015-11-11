class FinishLessonMailer < ApplicationMailer
  def notify(notification)
    @to_user = notification.to_user
    @from_user = notification.from_user
    @score_added = notification.data[:score_added]
    @lessons = Lesson.where(id: notification.data[:lesson_id]).map(&:name).join(', ')
    mail to: @to_user.email, subject: "#{@from_user.first_name} hoàn thành bài học"
  end
end
