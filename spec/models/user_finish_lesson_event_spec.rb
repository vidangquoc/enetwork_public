require 'spec_helper'

describe UserPointReviewedEvent do
  
  describe 'methods' do
    
    describe 'process' do
      
      before :each do
        
        @user, @friend1, @friend2, @not_a_friend = 4.Users
                
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}])
        
        @event = UserFinishLessonEvent.new
        @event.user_id = @user.id
        @event.data[:lesson_id] = 1
        @event.data[:score_added] = 5
        
      end
      
      it 'notifies all friends about the event' do
        @event.process
        expect(NotificationFinishLesson.find_by(from_user_id: @user.id, to_user_id: @friend1)).not_to be nil
        expect(NotificationFinishLesson.find_by(from_user_id: @user.id, to_user_id: @friend2)).not_to be nil
      end
      
      it "does not notify non-friend users" do
        @event.process
        expect(NotificationFinishLesson.find_by(to_user_id: @not_a_friend)).to be nil
      end
      
      it "provides the notifications with neccessary data" do
        
        @event.process
        notification = NotificationFinishLesson.find_by(from_user_id: @user.id, to_user_id: @friend1)
        expect(notification.data[:score_added]).to be 5
        expect(notification.data[:lesson_id]).to eq [1]
        
      end
      
      it "sets half an hour for notification defer time" do
        
        @event.process
        now = DateTime.now
        defered_time = NotificationFinishLesson.find_by(to_user_id: @friend1).defer_until
        
        expect(defered_time.to_i).to be > (now + 30.minutes).to_i - 1
        expect(defered_time.to_i).to be < (now + 30.minutes).to_i + 1
        
      end
      
      context "A notification of the same type with the same 'from_user_id' and 'to_user_id' exists" do
        
        before :each do
          
          @existing_notification_defer_until = DateTime.now - 5.minutes
          
          @existing_notification = NotificationFinishLesson.create({
            from_user_id: @user.id,
            to_user_id: @friend1.id,
            defer_until: @existing_notification_defer_until,
            data: {score_added: 5, lesson_id: [1]}
          })
          
        end
          
        context "The existing notification hasn't been processed" do
          
          it "does not create a new notification" do            
            @event.process
            expect(NotificationFinishLesson.where(from_user_id: @user.id, to_user_id: @friend1.id).count).to eq 1
          end
          
          it "updates 'lesson_id' 'score_added' and 'defer_until' of the existing notification" do
            
            @event.data[:lesson_id] = 2
            @event.process
            @existing_notification.reload
            now = DateTime.now
            
            expect(@existing_notification.defer_until.to_i).to be > (now + 30.minutes).to_i - 1
            expect(@existing_notification.defer_until.to_i).to be < (now + 30.minutes).to_i + 1
            expect(@existing_notification.data[:score_added]).to be 10
            expect(@existing_notification.data[:lesson_id]).to eq [1, 2]
            
          end
          
        end
        
        context "The existing notification has been processed" do
          
          before :each do
            @existing_notification.update_attribute :is_processed, true
          end
          
          it "creates a new notification" do            
            @event.process
            expect(NotificationFinishLesson.where(from_user_id: @user.id, to_user_id: @friend1.id).count).to eq 2
          end
          
          it "does not update 'score_change' and 'defer_until' of the existing notification" do
            
            @event.process
            @existing_notification.reload
            now = DateTime.now
            
            expect(@existing_notification.defer_until.to_i).to be @existing_notification_defer_until.to_i
            expect(@existing_notification.data[:score_added]).to be 5
            
          end
          
        end
        
      end
      
    end
    
  end
  
end