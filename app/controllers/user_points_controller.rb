class UserPointsController < ApplicationController
  
  def review
    
    @around_levels = current_user.level.around_levels
    
    @total_points = current_user.user_points.size
    
    @total_due_points = current_user.user_points.due.size
    
    if @total_due_points > 0    
      @points = get_points_to_review
      @mode = 'reviewing'
    else
      @points = get_new_points_to_learn
      @mode = 'learning'
    end
    
  end
  
  def init_review
    
    @around_levels = current_user.level.around_levels
    
    @number_of_learnt_points = current_user.user_points.size
    
    @number_of_due_points = current_user.user_points.due.size
    
    if @number_of_due_points > 0    
      @points = get_points_to_review
      @mode = 'reviewing'
    else
      @points = get_new_points_to_learn
      @mode = 'learning'
    end
    
  end
  
  def process_review
    
    mode = params[:mode]
    
    if mode == 'reviewing'
      
      @process_review_result = current_user.process_review(params[:reminded_times])
      @number_of_due_points = current_user.user_points.due.size
      
      if @number_of_due_points == 0
      
        @new_points_to_learn = get_new_points_to_learn
        
      else
        
        @points_to_review = get_points_to_review
        
      end
    
    else
      
      @process_review_result = current_user.put_points_to_bag(params[:reminded_times].keys)
      @new_points_to_learn = get_new_points_to_learn
      @number_of_due_points = 0
      @number_of_learnt_points = params[:reminded_times].keys.count
      
    end
    
    @around_levels = current_user.reload.level.around_levels if @process_review_result[:level_changed] != 0
  
  end
  
  def make_points_due
    if current_user.email == "laogiangongan@yahoo.com.vn"
      current_user.user_points.update_all review_due_date: DateTime.now - 1.days
      render text: "All points have been made due"
    else
      render text: "Not a valid test user"
    end
  end
  
  private
  
  def get_points_to_review
    current_user.points_for_review(Constants.reviewing_number_of_points)
  end
  
  def get_new_points_to_learn
    current_user.new_points_to_learn(Constants.reviewing_number_of_points)
  end
  
end