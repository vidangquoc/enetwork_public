Given(/^I have singed in$/) do
  @lesson1, @lesson2 = 2.Lessons.belongs_to(2.Level)
  @user = User.one.belongs_to(@lesson1, associate: :current_lesson)
  @user.belongs_to @user.current_lesson.level
  
  signin @user
  
end

Then(/^I see my current level$/) do
  page.should have_css("#current_level")
end

Then(/^I see my next goal$/) do
  page.should have_css("#next_goal")
end

Then(/^I see a button for me to take test$/) do
  has_link href: pre_test_path
end