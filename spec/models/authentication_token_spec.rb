require 'spec_helper'

RSpec.describe AuthenticationToken, type: :model do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:authentication_token)
    end      
    
    it { is_expected.to validate_presence_of(:user_id) }      
    
    it { is_expected.to validate_presence_of(:token) }
    
    it { is_expected.to validate_uniqueness_of :token }
    
    it { is_expected.to validate_presence_of :user_type }
    
    it { is_expected.to validate_inclusion_of(:user_type).in_array(['anonymous', 'active', 'just_registered']) }
       
  end
  
end
