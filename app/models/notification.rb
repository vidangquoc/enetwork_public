class Notification < ActiveRecord::Base
  
  belongs_to :to_user, class_name: 'User', foreign_key: :to_user_id
  belongs_to :from_user, class_name: 'User', foreign_key: :from_user_id
  serialize :data, Hash
  
  def process
    update_attribute :is_processed, true
    send_email
    create_push_notifications
  end
  
  def event_type
    self.class.name
  end
  
  protected
  
  def create_push_notifications
    to_user.device_keys.each do |device_key|
      PushNotification.create! build_push_notification(device_key)
    end
    
  end
  
  def build_push_notification(device_key)
    #Child classes are expected to overide this method to provide the appropriate message
    {to_user_id: to_user.id, to_device_key: device_key.key, platform: device_key.platform, message: 'hi'}
  end
  
  def send_email
    #Child classes are expected to overide this method to send email to user
  end
    
end

class << Notification
  
  def process
    get_notifications_to_process.find_each do |notification|
      notification.process
    end
  end
  
  def get_notifications_to_process
    where(is_processed: false).where(['defer_until IS NULL OR defer_until < ?', DateTime.now ])
  end
  
end
