FactoryGirl.define do
  factory :push_notification do
    to_user_id 1
    message "This is a message"
    sent false
    platform 'android'
    to_device_key 'A_DEVICE_KEY'
  end

end
