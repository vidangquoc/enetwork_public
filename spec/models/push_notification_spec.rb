require_relative '../spec_helper'

describe PushNotification do
  
  describe 'validations' do
    
    subject do
      stub_rpush_apps
      FactoryGirl.create(:push_notification)
    end      
    
    it { should validate_presence_of(:to_user_id) }
    
    it { should validate_presence_of(:message) }
    
    it { should validate_presence_of(:to_device_keys) }
    
    it { should validate_presence_of(:platform) }
    
  end
  
  describe 'callbacks' do
    
    describe 'after create' do
      
      it 'create corresponding rpush notification' do
        
        PushNotification.create_rpush_app_for_android
        
        push_notification = FactoryGirl.build :push_notification
        push_notification.platform = 'android'
        push_notification.save!
        
        expect(Rpush::Gcm::Notification.count).to be 1
        
        
      end
      
    end
    
  end

end
