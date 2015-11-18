class UserAction < ActiveRecord::Base
  
  serialize :data, Hash
  
  belongs_to :user
  
  after_create :process
  
  def process
    detect_and_create_reach_new_level_event
    detect_and_create_overcome_friend_events
  end
  
  private
  
  def detect_and_create_reach_new_level_event
    
    old_level = Level.find(data.fetch(:old_level_id))
    new_level = Level.find(data.fetch(:new_level_id))
    
    if new_level.highest_score > old_level.highest_score
      
      UserReachNewLevelEvent.create user_id: user_id, data: {new_level_id: new_level.id}
      
    end
    
  end
  
  def detect_and_create_overcome_friend_events
    
    score_change = data.fetch(:score_change)
    
    overcome_friends = user.friends.where(["score >= ? AND score < ?", user.score - score_change, user.score])
    
    overcome_friends.each do |friend|
      UserOvercomeFriendEvent.create user_id: user.id, data: {friend_id: friend.id, score_diff: user.score - friend.score}
    end
    
  end  
  
end
