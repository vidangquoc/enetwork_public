FactoryGirl.define do
  factory :authentication_token do
    user_id 1
    token 1
    user_type 'active'
  end
end
