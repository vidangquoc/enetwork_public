Given(/^I have signed in$/) do
  @user = User.one.belongs_to(Level.one).belongs_to(Lesson.one, associate: :current_lesson)  
  signin @user  
end