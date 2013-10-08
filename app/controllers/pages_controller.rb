class PagesController < ApplicationController
  
  skip_before_filter :authenticate
  
  def home       
    @user = User.new    
  end
  
  def about_us
    
  end  
  
end