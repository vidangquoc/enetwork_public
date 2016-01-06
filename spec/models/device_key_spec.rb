require_relative '../spec_helper'

describe DeviceKey do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:device_key)
    end      
    
    it { should validate_presence_of(:user_id) }
    
    it { should validate_presence_of(:platform) }
    
    it { should validate_inclusion_of(:platform).in_array(['ios', 'android'])}
    
    it { should validate_presence_of(:key) }
    
    it { should validate_uniqueness_of(:key).scoped_to(:platform)}
    
  end

end
