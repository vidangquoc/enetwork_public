require_relative '../spec_helper'

describe PushNotification do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:push_notification)
    end      
    
    it { should validate_presence_of(:to_user_id) }
    
    it { should validate_presence_of(:message) }
    
    it { should validate_presence_of(:to_device_key) }
    
    it { should validate_presence_of(:platform) }
    
  end

end
