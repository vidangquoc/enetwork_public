class Notification < ActiveRecord::Base
  
  belongs_to :to_user, class_name: 'User'
  belongs_to :from_user, class_name: 'User'
  serialize :data, Hash
  
  def process
    update_attribute :is_processed, true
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
