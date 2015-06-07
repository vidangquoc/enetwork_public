class UserPointsController < ApplicationController
  
  def review
    
    @total_points = current_user.user_points.size
    
    @total_due_points = current_user.user_points.due.size
        
    @points = current_user.points_for_review(Constants.reviewing_number_of_points) if @total_due_points > 0   
        
  end
  
  def process_review
        
    params[:reminded_times].each_pair do |id, reminded_times|
      user_point = current_user.user_points.detect{ |point| point.point_id == id.to_i }
      user_point.process_review(reminded_times.to_i)
    end if !params[:reminded_times].nil?
              
    current_user.save!
      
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
