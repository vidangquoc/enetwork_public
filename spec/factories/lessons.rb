# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do
  factory :lesson do
    sequence(:name) {|n| "Lesson #{n}" }
    content <<-CONTENT
              I don't know why you said goodbye, just let me know you didn't go forever my love.
              Please tell me why you said goodbye, just let me know you didn't go forever my love.
             CONTENT
    syllabus_id 0
    active true
    master_lesson_id nil
  end
end
