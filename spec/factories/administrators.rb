# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :administrator do
    
    email "super@hocthuoclongtienganh.com"
    password "vidaica"    
    role "super"
    
    factory :moderator do
      email 'moderator@hocthuoclongtienganh.com'
      role 'moderator'
    end
    
  end
end
