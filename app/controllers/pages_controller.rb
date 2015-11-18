class PagesController < ApplicationController
  
  skip_before_filter :authenticate, except: [:top_friends]
  
  def home    
    redirect_to points_review_path if signed_in?
  end
  
  def top_friends
    @top_friends = current_user.top_friends(10)
  end
  
  def about_us
    
  end  
  
end