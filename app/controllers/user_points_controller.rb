class UserPointsController < ApplicationController
  
  def review
    
    @around_levels = current_user.level.around_levels
    
    @total_points = current_user.user_points.size
    
    @total_due_points = current_user.user_points.due.size
        
    @points = current_user.points_for_review(Constants.reviewing_number_of_points) if @total_due_points > 0   
        
  end
  
  def process_review
           
    @process_review_result = current_user.process_review(params[:reminded_times])
    
    @around_levels = current_user.reload.level.around_levels if @process_review_result[:level_changed] != 0
    
    @number_of_due_points = current_user.user_points.due.size
    
    if @number_of_due_points == 0
      
      @compliment = Compliment.find_compliment(
                              for_task: 'review',
                              for_gender: current_user.gender,
                              from: (current_user.relationship_to_beloved.blank? ? 'system' : current_user.relationship_to_beloved )
                            )
    else
      
      @points_to_review = current_user.points_for_review(Constants.reviewing_number_of_points)
      
    end
  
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
  
  def get_user_points(args)
    reviewed_point_ids = params[:reminded_times].keys
    user_points = current_user.user_points.where(['id IN (?)', reviewed_point_ids])
    user_points
  end
  
end
