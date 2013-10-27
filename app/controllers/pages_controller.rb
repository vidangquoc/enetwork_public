class PagesController < ApplicationController
  
  skip_before_filter :authenticate
  
  def home    
    @top_people = current_user.top_friends(10).to_a if signed_in?
  end
  
  def about_us
    
  end  
  
end