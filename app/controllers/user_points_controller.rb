class UserPointsController < ApplicationController
  
  def review
    
    if request.post?
           
      render :json => current_user.points_for_review( params[:number_of_points].to_i ).to_json(:include => :main_example)
      
    end
    
  end
  
  def process_review
    
    params[:reminded_times].each_pair do |id, reminded_times|
      user_point = current_user.user_points.detect{ |point| point.point_id == id.to_i }
      user_point.process_review(reminded_times.to_i)
    end
              
    if current_user.save
      
      compliment = Compliment.find_compliment(
                                for_task: 'review',
                                for_gender: current_user.gender,
                                from: (current_user.relationship_to_beloved.blank? ? 'system' : current_user.relationship_to_beloved )
                              )
      
      render :json => {status: 'ok', due_points: current_user.user_points.due.size, compliment: compliment }
      
    else
      render :json => {status: 'failed', message: 'Lỗi! Không thể lưu dữ liệu'}
    end          
    
  end
  
  private
  
  def get_user_points(args)
    reviewed_point_ids = params[:reminded_times].keys
    user_points = current_user.user_points.where(['id IN (?)', reviewed_point_ids])
    user_points
  end
  
end
