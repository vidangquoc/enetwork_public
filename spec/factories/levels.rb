# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  
  factory :level do
    
    sequence(:name){|n| "Level #{n}" }
    
    sequence(:image) do |n|
      File.new(Rails.root.join('spec','factories','sample_images', 'levels', "#{(n-1)%5 + 1}.png"))
    end
    
    sequence(:highest_score){|n| n*300}
    
    factory :another_level do
    end
    
    factory :invalid_level do
      name ""
    end
  
  end
    
end