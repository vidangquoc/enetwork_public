Given(/^I have no points in my point bag$/) do
  @user = User.one.belongs_to(Level.one).belongs_to(Lesson.one, associate: :current_lesson) 
  signin @user 
end
When(/^I visit point review page$/) do
  visit points_review_path
end
Then(/^I am notified that I should take a test first to have points in my point bag$/) do
  page.should have_css("#empty_point_list_notice")
end
Then(/^I see a link to the page for taking test$/) do
  has_link href: test_path
end
