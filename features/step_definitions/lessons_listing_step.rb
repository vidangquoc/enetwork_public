Given(/^I visit lesson listing page$/) do
  
  #set context
  @user = User.one
  5.Levels  
  @user.belongs_to  Level.third
  @lesson1                = Level.first.has_1_lessons(:here).first
  @lesson2                = Level.second.has_1_lessons(:here).first
  @lesson3_1, @lesson3_2  = Level.third.has_2_lessons(:here)
  @lesson4                = Level.fourth.has_1_lessons(:here).first
  @lesson5                = Level.fifth.has_1_lessons(:here).first
  
  @user.belongs_to(@user.level.lessons.first, associate: :current_lesson)
  
  signin @user
  visit lessons_path
  
end

Then(/^I see a list of lessons of my current level and previous levels$/) do
  
  has_link(id: "lesson_#{@lesson1.id}",   href: lesson_path(@lesson1) )
  has_link(id: "lesson_#{@lesson2.id}",   href: lesson_path(@lesson2) )
  has_link(id: "lesson_#{@lesson3_1.id}", href: lesson_path(@lesson3_1) )
  has_link(id: "lesson_#{@lesson3_2.id}", href: lesson_path(@lesson3_2) )
  
end

Then(/^The lessons are sorted by the order of their levels$/) do
  get_ids('lesson').should == [@lesson1, @lesson2, @lesson3_1, @lesson3_2].map(&:id)
end
