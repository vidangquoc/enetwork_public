require 'spec_helper'

describe Notification do
  
  describe "methods" do
    
    describe "process" do
      it "updates is_processed flag to true" do
        notification = Notification.one
        notification.process
        expect(notification.is_processed?).to be true
      end
    end
    
    describe "Class#process" do
      
      it "calls Class#get_notifications_to_process to get notification" do
        expect(Notification).to receive(:get_notifications_to_process).and_return(Notification.none)
        Notification.process
      end
      
      it "processes loaded notifications" do
        @noti1, @noti2 = 2.Notifications
        Notification.process
        expect(@noti1.reload.is_processed?).to be true
        expect(@noti2.reload.is_processed?).to be true
      end
      
    end
    
    describe "Class#get_notifications_to_process" do
      
      before :each do
        @noti1, @noti2 = 2.Notifications        
      end
      
      it "gets un-processed notifications" do
        expect(Notification.get_notifications_to_process.map(&:id)).to eq([@noti1, @noti2].map(&:id))
      end
      
      it "does not get processed notifications" do
        @noti2.update_attribute :is_processed, true
        expect(Notification.get_notifications_to_process.map(&:id)).to eq([@noti1.id])
      end
      
      it "does not get notifications that are still deferred" do
        @noti2.update_attribute :defer_until, DateTime.now + 1.hour
        expect(Notification.get_notifications_to_process.map(&:id)).to eq([@noti1.id])
      end
      
    end
    
  end
  
end
