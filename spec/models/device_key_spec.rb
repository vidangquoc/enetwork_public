require_relative '../spec_helper'

describe DeviceKey do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:device_key)
    end      
    
    it { is_expected.to validate_presence_of(:user_id) }
    
    it { is_expected.to validate_presence_of(:platform) }
    
    it { should validate_inclusion_of(:platform).in_array(['ios', 'android'])}
    
    it { is_expected.to validate_presence_of(:key) }
    
    it { should validate_uniqueness_of(:key).scoped_to(:platform)}
    
  end
  
  describe 'methods' do
    
    before :each do
      @device_key = FactoryGirl.create(:device_key, platform: 'android', key: 'old_key')
    end

    describe 'Class#change_key' do
      
      it 'changes old_key to new key' do
        
        @device_key.update platform: 'android', key: 'old_key'
        
        DeviceKey.change_key('android', @device_key.key, 'new_key')
        
        expect(@device_key.reload.key).to eq 'new_key'
        
      end
      
      it 'does not change the key if the platform does not match' do
        
        @device_key.update platform: 'ios', key: 'old_key'
        
        DeviceKey.change_key('android', @device_key.key, 'new_key')
        
        expect(@device_key.reload.key).to eq 'old_key'
        
      end
      
    end
    
    describe 'Class#delete_key' do
      
      it 'deletes the key' do
        
        @device_key.update platform: 'android', key: 'deleted_key'
        
        DeviceKey.delete_key('android', 'deleted_key')
        
        expect(DeviceKey.find_by key: 'deleted_key').to be nil
        
      end
      
      it 'does not delete the key if the platform does not match' do
        
        @device_key.update platform: 'ios', key: 'deleted_key'
        
        DeviceKey.delete_key('android', 'deleted_key')
        
        expect(DeviceKey.find_by key: 'deleted_key').not_to be nil
        
      end
      
    end
    
  end

end
