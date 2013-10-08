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
      render :json => {status: 'ok', message: 'Data updated'}
    else
      render :json => {status: 'failed', message: 'Cannot save data'}
    end          
    
  end  
  
end
