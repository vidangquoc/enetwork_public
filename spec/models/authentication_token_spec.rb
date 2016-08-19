require 'spec_helper'

RSpec.describe AuthenticationToken, type: :model do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:authentication_token)
    end      
    
    it { is_expected.to validate_presence_of(:user_id) }      
    
    it { is_expected.to validate_presence_of(:token) }
    
    it { is_expected.to validate_uniqueness_of :token }
       
  end
  
  describe "methods" do
    
    describe "Class#create_for_user" do
      
      it "creates an authentication token for specified user" do
        
        AuthenticationToken.create_for_user(1)
        
        auth_token = AuthenticationToken.first
        
        expect(auth_token).not_to be nil
        
        expect(auth_token.user_id).to be 1
        
      end
      
      it "returns the newly created token" do
        
        expect(AuthenticationToken.create_for_user(1)).not_to be nil
        
      end
      
    end
    
  end
  
end
