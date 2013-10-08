Given(/^A lesson exists$/) do
  #context
  @lesson = Lesson.one
  @category1, @category2 = Category.create_2
  @point1, @point2, @point3, @point4 = @lesson.has_4_points(:here)
  @category1.has [@point1, @point3]
  @category2.has [@point2, @point4]  
end
And(/^I view the lesson$/) do
  visit lesson_path(@lesson)
end

Then(/^I see content of the lesson$/) do
  page.should have_css("#lesson_content")
end
Then(/^I see lists of points grouped in categories$/) do
    
  page.should have_css("#category_#{@category1.id} #point_#{@point1.id}")
  page.should have_css("#category_#{@category1.id} #point_#{@point3.id}")
  
  page.should have_css("#category_#{@category2.id} #point_#{@point2.id}")
  page.should have_css("#category_#{@category2.id} #point_#{@point4.id}")
  
end
Then(/^Categories are sorted by their pre\-defined positions in accending order$/) do
  get_ids('category').should == [@category1, @category2].sort_by(&:position).map(&:id)  
end
Then(/^I can open the associated video of the lesson$/) do
  page.should have_css("#lesson_video")
end

Given(/^Some category has no points$/) do
  @category2.points.destroy_all
end
Then(/^I don't see that category listed$/) do
  page.should_not have_css("#category_#{@category2.id}")
end
