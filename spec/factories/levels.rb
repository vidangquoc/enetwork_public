# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  
  factory :level do
    
    sequence(:number){|n| n}
    
    sequence(:name){|n| "Level #{n}" }
    
    factory :another_level do      
    end
    
    factory :invalid_level do
      name ""
    end
  
  end
    
end
