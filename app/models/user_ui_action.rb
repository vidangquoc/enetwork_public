class UserUiAction < ActiveRecord::Base
  
  validates :user_id, {
    :presence => true
  }
  
  validates :action, {
    :presence => true
  }
  
  validates :action_time, {
    :presence => true
  }
  
end
