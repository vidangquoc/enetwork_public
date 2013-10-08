# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :user do
    first_name "Vi"
    middle_name "Quoc "
    last_name "Dang"    
    email "dangquocvi@gmail.com"
    nickname "vidaica"
    password "vidaica"
    password_confirmation "vidaica"
    birthday_year 1981
    birthday_month 5
    birthday_day 1
    gender "male"    
    after(:build) do |user|
      user.status = User::STATUSES[:active] # for attribute that is not attr_accessible
    end
  end
end
