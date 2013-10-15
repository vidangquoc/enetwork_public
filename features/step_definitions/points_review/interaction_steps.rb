Given(/I am on point review page/) do
    
  @user = User.one
  @user.has_20_user_points(:here).belongs_to(20.Points, :here).each_has_3_examples.belongs_to( 20.Sounds(:factory) )
  choose_main_example_for_points
  signin @user
  visit points_review_path
  
end
And (/^I choose English to Vietnamease as review mode$/) do
  select 'review_mode', 'EN => VI'
end
And(/^I choose Normal as learning method$/) do
  uncheck 'learn_by_example'
end
And(/^I get (\d+) points for review$/) do |number_of_points|  
  fillin 'number_of_points', number_of_points
  click 'start_review'
  ajax_complete?
  @point_ids = get_ids('reviewed_point')  
end


Then(/^I see the first point shown on display screen$/) do
  get_text("current_point").should == Point.find( get_ids('reviewed_point').first ).content
end
But(/^I don't hear sound of the first point$/) do
  Lg.manual_check.log "Sound should not be played when the first point is first displayed" 
end


When(/^I click to see next point$/) do 
  click "next_point"  
end
Then(/^I see the next point shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find(@point_ids[1]).content
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[1]
end
Then(/^I hear sound of the next point$/) do
  Lg.manual_check.log "Sound should be played when viewing next point" 
end


Then(/^Content of the current point is shown as title of reminding box$/) do
  get_text("remind_title").should == Point.find( get_id 'current_point').content
end
Then(/^Meaning of the current point is shown as content of reminding box$/) do
  get_text("remind_content").should == Point.find( get_id 'current_point' ).meaning
end
And(/^Example of the point is shown on display screen$/) do
  Point.find( get_id 'current_point' ).examples.map(&:content).should be_include( get_text 'current_point' )
end


Given(/^I am in the midle of the point list$/) do
  3.times{ click "next_point" }
end
Then(/^I see the previous point shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find( @point_ids[2] ).content
end
Then(/^I hear sound of the previous point$/) do
  Lg.manual_check.log "Sound should by played when viewing privous point" 
end


When(/^I click to hear sound of current point$/) do
  @user_point = @user.user_points.where(:point_id => get_id('current_point') ).first  
  click "listen_sound"
end
Then(/^I hear sound of the current point$/) do
  Lg.manual_check.log('Please check sound when hearing point sound in English to Vietnamease mode')
end
Then(/^I am not considered to get reminding on the current point$/) do
  click 'finish_review'
  @user_point_refresh = UserPoint.find( @user_point.id )
  @user_point_refresh.reminded_times.should ==  @user_point.reminded_times
end


Given(/^If some points are reminded on current turn, on next turned only reminded points are displayed$/) do |table|
  
  headers_keys = {
    'TURN'             => :turn,
    'DISPLAYED POINTS' => :displayed_points,
    'REMINDED POINTS'  => :remindeds_points
  }
  
  table = table.raw.to_hashes headers_keys
  
  table.first(2).each do |row|
    turn = row[:turn].to_i
    displayed_points = row[:displayed_points].split(',').map(&:to_i)
    reminded_points = row[:remindeds_points].split(',').map(&:to_i)
    
    if turn == 1
      click "remind" if reminded_points.include?( get_id 'current_point' )
      (displayed_points.count - 1).times do
        click 'next_point'
        click "remind" if reminded_points.include?( get_id 'current_point' )
      end  
    else
      displayed_points.each do |id|
        click 'next_point'
        get_id('current_point').should == id
        click "remind" if reminded_points.include?( get_id 'current_point' )
      end  
    end
    
  end
  
end


Given(/^Some points on current turn are reminded$/) do
  @reminded_point_ids = []
  (@point_ids.count-1).times do
    click 'next_point'
    if [true, false].sample
      click "remind"
      @reminded_point_ids << get_id("current_point")
    end  
  end  
end
Then(/^On the next turn, when I click to see previous point, only reminded points are displayed$/) do  
  @reminded_point_ids.count.times do
    click 'next_point'
  end
  @reminded_point_ids.count.times do
    click 'previous_point'
    @reminded_point_ids.include?(get_id "current_point" ).should be_true
  end
end


Then(/^On next turn, I try to click back to current turn$/) do
  2.times { click 'next_point' }
  3.times { click 'previous_point' }    
end
Then(/^I can only reach to the first point of the next turn$/) do
  get_id("current_point").should == @reminded_point_ids.first
end


Then(/^On the next turn, none-reminded points are un-highlighted and reminded points are highlighted$/) do
  click 'next_point'  
  get_ids('inactive_point').sort.should == (@point_ids - @reminded_point_ids).sort
  get_ids('active_point').sort.should == @reminded_point_ids.sort
end


When(/^I confirm that I have finished reviewing$/) do
  click 'finish_review'
  ajax_complete?
end
Then(/^I see that point list is empty$/) do
  get_ids('reviewed_point').should be_empty
end
Then(/^I see that point screen is empty$/) do
  get_text("current_point").should == ''  
end


When(/^I switch review mode to "Vietnamease to English"$/) do
  select 'review_mode', 'VI => EN'  
end
Then(/^Meaning of points is displayed on point list$/) do
  @point_id = get_id("current_point")
  get_text( "point_#{@point_id}" ).should == Point.find(@point_id).meaning
end
Then(/^Meaning of points is displayed on point screen$/) do
  get_text( 'current_point' ).should == Point.find(@point_id).meaning
end

#
And (/^I choose Vietnamease to English as review mode$/) do
  select 'review_mode', 'VI => EN'
end


Then(/^I see meaning of the first point shown on display screen$/) do
  get_text("current_point").should == Point.find(@point_ids.first).meaning
end


Then(/^I see meaning of the next point shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find(@point_ids[1]).meaning
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[1]
end
Then(/^I don't hear sound of the next point$/) do
  Lg.manual_check.log 'Check that sound is not played when moving to next point in Vietnamease to English review mode'
end


Then(/^I see meaning of the previous point shown on display screen and highlighted on point list$/) do
  find("#current_point").text().should == Point.find( @point_ids[2] ).meaning
end
Then(/^I don't hear sound of the previous point$/) do
  Lg.manual_check.log 'Check that sound is not played when moving back previous point in Vietnamease to English review mode'
end


When(/^I get reminding for the current point$/) do
  click 'remind'
end


Then(/^I am considered to get reminding on the current point$/) do
  @user_point_refresh = UserPoint.find( @user_point.id )
  ( @user_point_refresh.reminded_times  - @user_point.reminded_times ).should == 1
end


When(/^I switch review mode to "English to Vietnamease"$/) do
  select 'review_mode', 'EN => VI'
end
Then(/^Conten of points is displayed on point list$/) do
  @point_id = get_id("current_point")
  get_text( "point_#{@point_id}" ).should == Point.find(@point_id).content
end
Then(/^Conten of points is displayed on point screen$/) do
  get_text( 'current_point' ).should == Point.find(@point_id).content
end


Given(/^I choose By Example as learning method$/) do
  check 'learn_by_example'
end
Then(/^Content of the main examples of the points are shown on point list$/) do
  point_id = get_id("current_point")
  get_text( "point_#{point_id}" ).should == Point.find( point_id ).main_example.content
end
Then(/^Content of the main example of the first point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_ids('reviewed_point').first ).main_example.content
end


Given(/^I switch learning method to Normal$/) do
  uncheck 'learn_by_example'
end
Then(/^Content of the points are shown on point list$/) do
  point_id = get_id("current_point")
  get_text( "point_#{point_id}" ).should == Point.find(point_id).content
end
Then(/^Content of the first point is shown on display screen$/) do
   get_text("current_point").should == Point.find( get_ids('reviewed_point').first ).content
end


Then(/^I don't hear any sound of the first point$/) do
  Lg.manual_check.log "In English To Vietnamease mode and Learn By Example method, sound should not be played when the first point is displayed "
end

When(/^I move to the next point$/) do
  click "next_point"
end
Then(/^Content of the main example of the next point is shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find(@point_ids[1]).main_example.content
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[1]
end
Then(/^I hear sound of the main example of the next point$/) do
  Lg.manual_check.log "In English To Vietnamease mode and Learn By Example method, sound of the main example should be played when moving to next point"
end


When(/^I move back to the previous point$/) do
   click "previous_point" 
end
Then(/^Content of the main example of the previous point is shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find( @point_ids[2] ).main_example.content
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[2]
end
Then(/^I hear sound of the main example of the previous point$/) do
  Lg.manual_check.log "In English To Vietnamease mode and Learn By Example method, sound of the main example should be played when moving to previous point"
end


Then(/^Content of the main example of the point is shown on display screen$/) do  
  get_text("current_point").should be_include(Point.find(@point_ids[0]).main_example.content)
end
Then(/^Meaning of the main example of the point is also shown on display screen$/) do
  get_text("current_point").should be_include(Point.find(@point_ids[0]).main_example.meaning)
end


Then(/^I hear sound of the main example of the current point$/) do
  Lg.manual_check.log "In English To Vietnamease mode and Learn By Example method, sound of the main example should be played when user click to listen to sound of the current point"
end


Then(/^Meaning of the main examples of the points are shown on point list$/) do
  @point_id = get_id("current_point")
  get_text( "point_#{@point_id}" ).should == Point.find(@point_id).main_example.meaning
end
Then(/^Meaning of the main example of the curren point is shown on point screen$/) do
  get_text("current_point").should == Point.find(@point_id).main_example.meaning
end


Then(/^Meaning of the main example of the first point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_ids('reviewed_point').first ).main_example.meaning
end


Then(/^Meaning of the main example of the next point is shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find(@point_ids[1]).main_example.meaning
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[1]
end
Then(/^I don't hear any sound of the next point$/) do
  Lg.manual_check.log "Learn By Example method and Vietnamease To English mode, sound should not be played when moving to next point"
end


Then(/^Meaning of the main example of the previous point is shown on display screen and highlighted on point list$/) do
  get_text("current_point").should == Point.find( @point_ids[2] ).main_example.meaning
  find(".highlighted_point")['data-id'].to_i.should == @point_ids[2]
end
Then(/^I don't hear any sound of the previous point$/) do
  Lg.manual_check.log "Learn By Example method and Vietnamease To English mode, sound should not be played when moving back to previous point"
end


Then(/^Content of the main example of the curren point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_id "current_point" ).main_example.content
end


Then(/^Meaning of the points are shown on point list$/) do
  point_id = get_id("current_point")
  get_text( "point_#{point_id}" ).should == Point.find(point_id).meaning
end
Then(/^Meaning of the current point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_id "current_point" ).meaning
end

Given(/^I switch learning method to By Example$/) do
  check 'learn_by_example'
end
Then(/^Content of the main example of the current point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_id 'current_point' ).main_example.content
end

Then(/^Meaning of the main example of the current point is shown on display screen$/) do
  get_text("current_point").should == Point.find( get_id 'current_point' ).main_example.meaning
end

