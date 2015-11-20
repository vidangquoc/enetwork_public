require "spec_helper"

describe UserOvercomeFriendEvent do
  
  describe "methods" do
    
    describe "process" do
      
      it "notifies the overcome friend about the change" do
        
        @user, @friend1, @friend2 = 3.Users
        event = UserOvercomeFriendEvent.create user_id: @user.id, data: {friend_id: @friend1.id, score_diff: 5}
        event.save #this will call #process method
        
        notification = NotificationOvercomeFriend.find_by from_user_id: @user.id, to_user_id: @friend1.id
        expect(notification).not_to be nil
        expect(notification.from_event_id).to be event.id
        
      end
    end
    
  end
  
end