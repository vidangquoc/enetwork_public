# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :category do    
    sequence (:name) { |n| "Category Name #{n}" }
    sequence (:position) {|n| n }
  end
end
