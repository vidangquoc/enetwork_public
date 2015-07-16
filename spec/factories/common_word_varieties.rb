FactoryGirl.define do
  factory :common_word_variety, :class => 'CommonWordVarieties' do
    common_word_id 1
content "MyString"
word_type "MyString"
meaning "MyString"
selected false
  end

end
