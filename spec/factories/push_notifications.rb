FactoryGirl.define do
  factory :push_notification do
    to_user_id 1
message "MyString"
sent false
  end

end
