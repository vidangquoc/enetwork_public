# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :user do
    first_name "Vi"
    middle_name "Quoc "
    last_name "Dang"    
    sequence(:email){ |n| "dangquocvi#{ n == 1 ? '' : "_#{n}" }@gmail.com" }
    #sequence(:nickname){ |n| "vidaica#{ n == 1 ? '' : "#{n.to_s.to_ascii_characters}" }" }
    password "vidaica"
    password_confirmation "vidaica"
    birthday_year 1981
    birthday_month 5
    birthday_day 1
    gender "male"
    level_id 0
    current_lesson_id 0
    after(:build) do |user|
      user.status = User::STATUSES[:active] # for attribute that is not attr_accessible
    end
  end
end
