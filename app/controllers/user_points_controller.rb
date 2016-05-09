class UserPointsController < ApplicationController
    
  #def init_review
  #  
  #  @around_levels = current_user.level.around_levels
  #  
  #  @number_of_learnt_points = current_user.user_points.size
  #  
  #  @number_of_due_points = current_user.user_points.due.size
  #  
  #  if @number_of_due_points > 0    
  #    @points = get_points_to_review
  #    @mode = 'reviewing'
  #  else
  #    @points = get_new_points_to_learn
  #    if @points.count > 0
  #      @mode = 'learning'
  #    else
  #      @points = get_points_to_review_early
  #      @mode = 'reviewing_early'
  #    end
  #  end
  #  
  #  render template: "user_points/init_review.json"
  #  
  #end
  
  def init_review
    
    @around_levels = current_user.level.around_levels
    
    @number_of_learnt_points = current_user.reviews.size
    
    @number_of_due_points = current_user.review_skills.due.size
    
    if @number_of_due_points > 0    
      @points = get_points_to_review
      @mode = 'reviewing'
      Log.debug @points.inspect
    else
      @points = get_new_points_to_learn
      if @points.count > 0
        @mode = 'learning'
      else
        @points = get_points_to_review_early
        @mode = 'reviewing_early'
      end
    end
    
    render template: "user_points/init_review.json"
    
  end
  
  def process_review
    
    mode = params[:mode]
    
    Log.debug params[:reminded_times]
    
    if mode == 'reviewing'
      
      @process_review_result = current_user.process_review(params[:reminded_times])
      @number_of_due_points = current_user.review_skills.due.size
      
      if @number_of_due_points == 0
      
        @new_points_to_learn = get_new_points_to_learn
        
      else
        
        @points_to_review = get_points_to_review
        
      end
      
    elsif mode == 'learning'
      
      @number_of_due_points = 0
      @process_review_result = current_user.put_points_to_bag(params[:reminded_times].keys)
      @number_of_learnt_points = params[:reminded_times].keys.count
      
      @new_points_to_learn = get_new_points_to_learn
      
      if @new_points_to_learn.count == 0
        @points_to_review = get_points_to_review_early
      end
    
    else
      
      @number_of_due_points = 0
      @new_points_to_learn = []
      @process_review_result = current_user.process_review(params[:reminded_times])
      @points_to_review = get_points_to_review_early
      
    end
    
    @around_levels = current_user.reload.level.around_levels if @process_review_result[:level_changed] != 0
    
    render template: "user_points/process_review.json"
  
  end

  def load_reviewing_points
    
    point_ids = params[:point_ids]
    
    if ! current_user.today_reviewed_points_exist?(point_ids)
    
      @around_levels = current_user.reload.level.around_levels
      
      @number_of_learnt_points = current_user.reviews.size
      
      @number_of_due_points = current_user.review_skills.due.size
  
      @points = Point.get_by_ids(point_ids)
      
      render template: "user_points/load_reviewing_points.json"
      
    else
      
      render json: {}, status: :conflict 
      
    end
    
  end
  
  def today_reviewed_points_exist
    if current_user.today_reviewed_points_exist?(params[:point_ids])
      render json: {exist: true}
    else
      render json: {exist: false}
    end
  end
    
  private
    
  def get_points_to_review
    current_user.points_for_review(Constants.reviewing_number_of_points)
  end
  
  def get_new_points_to_learn
    current_user.new_points_to_learn(Constants.reviewing_number_of_points)
  end
  
  def get_points_to_review_early
    current_user.points_for_review_early(Constants.reviewing_number_of_points)
  end
  
end