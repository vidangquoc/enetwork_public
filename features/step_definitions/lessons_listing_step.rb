Given(/^I visit lesson listing page$/) do  
    
  9.Lessons.belongs_to 3.Levels
  
  Level.first.update_attribute(:number, Level.last.number + 1)
  
  Level.all.each {|level| level.lessons.last.move_higher  } # change lesson position
  
  Lesson.all.to_a.sample(3).each {|lesson| lesson.update_attribute :active, false  }
    
  visit lessons_path  
  
end

Then(/^I see a list of all active lessons$/) do  
  get_ids('lesson').sort.should == Lesson.where(['active=?', true]).map(&:id).sort
end

Then(/^I see lessons are grouped into their corresponding levels$/) do
  
  Level.all.each do |level|
    
    level.lessons.where(['active=?', true]).each do |lesson|
      
      page.should have_css("#level_#{level.id} #lesson_#{lesson.id}")
      
    end
    
  end
  
end

Then(/^The lessons are sorted ascendingly according to their positions$/) do
  
  Level.all.each do |level|
    
    expected_lesson_ids = level.lessons.where(['active=?', true]).order('position asc').map { |lesson| lesson.id }
      
    lesson_ids_on_pages = page.all("#level_#{level.id} .lesson").map{|element| element['data-id'] }.map(&:to_i)
    
    lesson_ids_on_pages.should == expected_lesson_ids    
    
  end
end

Then(/^The levels are also sorted ascendingly according to their positions$/) do
  get_ids('level').should == Level.order('number asc').map(&:id)
end


