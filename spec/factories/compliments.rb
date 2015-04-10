FactoryGirl.define do
  factory :compliment do
    from "MyString"
    for_task "MyString"
    content "MyString"
    for_correctness_level 0
  end
end
