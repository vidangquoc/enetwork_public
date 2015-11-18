require 'spec_helper'

describe NotificationReachNewLevel do
  
  describe 'methods' do
    
    describe 'process' do
      
      before :each do
        @level1, @level2 = 2.Levels
        @from_user, @to_user = 2.Users
        @notification = NotificationReachNewLevel.create(
                                                        from_user_id: @from_user.id,
                                                        to_user_id: @to_user.id,
                                                        data: {new_level_id: @level2.id}
                                                      )
      end
      
      it "updates 'is_processed'" do
        expect{@notification.process}.to change{@notification.is_processed}.from(false).to(true)
      end
      
      it "sends notification email to receiver" do
        @notification.process
        last_email = ActionMailer::Base.deliveries.last
        expect(last_email.to).to eq [@to_user.email]
        expect(last_email.html_part.body).to match(@level2.name)
      end
      
    end
    
  end
  
end