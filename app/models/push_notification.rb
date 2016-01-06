class PushNotification < ActiveRecord::Base
  
  validates :to_user_id, {
    presence: true
  }
  
  validates :message, {
    presence: true
  }
  
  validates :to_device_key, {
    presence: true
  }
  
  validates :platform, {
    presence: true
  }
  
end
