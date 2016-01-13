class DeviceKey < ActiveRecord::Base
  
  attr_accessor :old_key
  
  PLATFORMS = ['ios', 'android']
  
  belongs_to :user
  
  validates :user_id, {
    presence: true
  }
  
  validates :key, {
    presence: true,
    uniqueness: {scope: :platform}
  }
  
  validates :platform, {
    presence: true,
    inclusion: PLATFORMS
  }
  
end
