class UserPointReviewedEvent < UserEvent
  
  def process
    
    user = User.find(user_id)
    new_notifications = []
    
    user.friends.each do |friend|
      
      existing_unprocessed_notification = NotificationPointReviewed.find_by(
                                                                            from_user_id: user.id,
                                                                            to_user_id: friend.id,
                                                                            is_processed: false
                                                                          )
      Log.debug existing_unprocessed_notification.inspect
      if existing_unprocessed_notification.nil?
        new_notifications.push(NotificationPointReviewed.new(
                                                         from_user_id: user.id,
                                                         to_user_id: friend.id, defer_until: DateTime.now + 30.minutes,
                                                         data: {score_change: data[:score_change]}
                                                        )
                              )
        
      else
        existing_unprocessed_notification.data[:score_change] = existing_unprocessed_notification.data[:score_change] + data[:score_change]
        existing_unprocessed_notification.defer_until = DateTime.now + 30.minutes
        existing_unprocessed_notification.save
      end
      
    end
    
    NotificationPointReviewed.import new_notifications if new_notifications.any?
    
  end
  
end