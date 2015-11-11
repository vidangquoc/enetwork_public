class UserOvercomeFriendEvent < UserEvent
  def process
    NotificationOvercomeFriend.create from_user_id: user_id, to_user_id: data[:friend_id]
  end
end