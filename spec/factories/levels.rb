# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  
  factory :level do
    
    sequence(:name){|n| "Level #{n}" }
    
    sequence(:image){|n| "level_#{n > 10 ? 10 : n}.gif" }
    
    sequence(:highest_score){|n| n*10}
    
    factory :another_level do
    end
    
    factory :invalid_level do
      name ""
    end
  
  end
    
end
