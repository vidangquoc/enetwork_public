require_relative '../spec_helper'

describe UserAction do
  
  describe "methods" do
    
    before :each do
        
      @user = User.one
      @friend1, @friend2, @friend3 = 3.Users
      @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
      @level1, @level2, @level3 = 3.Levels
      
      @user_action = UserAction.new(
                                   user_id: @user.id,
                                   data: {
                                     old_level_id: @level1.id,
                                     new_level_id: @level1.id,
                                     score_change: 0
                                    }
                                  )
      
    end
    
    describe "process" do
      
      context "user's level has gone up" do      

        it "creates a 'ReachNewLevel' event" do
          
          @user_action.data = @user_action.data.merge({old_level_id: @level2.id, new_level_id: @level3.id})
          
          @user_action.save # will call #process method
          
          event = UserReachNewLevelEvent.first
          
          expect(event.data[:new_level_id]).to be @level3.id
          
        end
        
      end
      
      context "the user overcomes friends" do
        
        it "creates 'OvercomeFriend' events do" do
          
          [@friend1, @friend2, @friend3, @user].serial_update score: [1,2,3,3]
          
          @user_action.data = @user_action.data.merge({score_change: 2}) # by adding 2 score to reach new score of 3, user has overcome @friend1 and @friend2
          
          @user_action.save # will call #process method
          
          expect(UserOvercomeFriendEvent.count).to be 2
          expect(UserOvercomeFriendEvent.all.map{|event| event.data[:friend_id]}.sort).to eq([@friend1.id, @friend2.id].sort)
          expect(UserOvercomeFriendEvent.all.map{|event| event.data[:score_diff]}.sort).to eq([1, 2].sort)
          
        end
        
      end
      
    end
    
    describe "overcome_friends" do
      
      it "returns overcome friends" do
        
        [@friend1, @friend2, @friend3, @user].serial_update score: [1,2,3,3]          
        @user_action.data = @user_action.data.merge({score_change: 2}) # by adding 2 score to reach new score of 3, user has overcome @friend1 and @friend2
        
        expect(@user_action.overcome_friends.map(&:id).sort).to eq [@friend1.id, @friend2.id].sort
        
      end
      
    end
    
  end
  
end
