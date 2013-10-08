# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :administrator do
    
    email "laogiangongan@gmail.com"
    password "vidaica"    
    role "super"
    
    factory :moderator do
      email 'camconuong@gmail.com'
      role 'moderator'
    end
    
  end
end
