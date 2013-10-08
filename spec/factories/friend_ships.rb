# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :friend_ship do
    user_id 1
    friend_id 1
    is_direct false
  end
end
