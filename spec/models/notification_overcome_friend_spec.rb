require 'spec_helper'

describe NotificationOvercomeFriend do
  
  describe 'methods' do
    
    describe 'process' do
      
      before :each do
        @from_user, @to_user = 2.Users
        @notification = NotificationOvercomeFriend.create(
                                                        from_user_id: @from_user.id,
                                                        to_user_id: @to_user.id,
                                                        data: {
                                                          score_diff: 10
                                                        }
                                                      )
      end
      
      it "updates 'is_processed'" do
        expect{@notification.process}.to change{@notification.is_processed}.from(false).to(true)
      end
      
      it "sends notification email to receiver" do
        @notification.process
        last_email = ActionMailer::Base.deliveries.last
        expect(last_email.to).to eq [@to_user.email]
      end
      
    end
    
  end
  
end