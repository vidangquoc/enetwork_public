# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  
  factory :question do
    
    sequence(:content) {|n| "Question #{n}" }
    point_id 0
    
    factory :valid_question do
      is_valid true
    end
    
    
  end
  
end

