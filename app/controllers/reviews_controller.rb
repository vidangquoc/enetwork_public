class ReviewsController < ApplicationController
      
  def init_review
    
    @around_levels = current_user.level.around_levels
    
    @number_of_learnt_points = current_user.reviews.size
    
    @number_of_due_points = current_user.number_of_due_points
    
    if @number_of_due_points > 0
      
      @points = get_points_to_review
      
      @mode = 'reviewing'
      
    else
      
      @points = get_new_points_to_learn
      
      if @points.count > 0
        
        @mode = 'learning'
        
      else
        
        @points = get_points_to_review_early
        
        @mode = 'reviewing_early'
        
      end
      
    end
    
    render template: "reviews/init_review.json"
    
  end
  
  def process_review
    
    mode = params[:mode]
    
    reminded_times = params[:reminded_times]
    
    if mode == 'reviewing'
      
      reminded_times = reminded_times.map{|item| [item['skill_id'], item['reminded_times'], item['is_mastered']]}
      
      @process_review_result = current_user.process_review(reminded_times)
      @number_of_due_points = current_user.number_of_due_points
      
      if @number_of_due_points == 0
      
        @new_points_to_learn = get_new_points_to_learn
        
      else
        
        @points_to_review = get_points_to_review
        
      end
      
    elsif mode == 'learning'
      
      point_ids = reminded_times.map{|item| item['point_id'] }.uniq
      mastered_skills = reminded_times.select{|item| item['is_mastered']}.map{|item| [item['point_id'], item['skill_symbol']] }
      
      @number_of_due_points = 0
      @process_review_result = current_user.put_points_to_bag(point_ids, mastered_skills)
      @number_of_learnt_points = point_ids.count
      
      @new_points_to_learn = get_new_points_to_learn
      
      if @new_points_to_learn.count == 0
        @points_to_review = get_points_to_review_early
      end
    
    else
  
      reminded_times = reminded_times.map{|item| [item['skill_id'], item['reminded_times'], item['is_mastered']]}  
           
      @number_of_due_points = 0
      @new_points_to_learn = []
      @process_review_result = current_user.process_review(reminded_times)
      @points_to_review = get_points_to_review_early
      
    end
    
    @around_levels = current_user.reload.level.around_levels if @process_review_result[:level_changed] != 0
    
    render template: "reviews/process_review.json"
  
  end

  def load_points_being_reivewed
    
    @mode = params[:mode]
    
    skills = params[:skills]
    
    if ! current_user.today_reviewed_skills_exist?(skills)
    
      @around_levels = current_user.reload.level.around_levels
      
      @number_of_learnt_points = current_user.reviews.size
      
      @number_of_due_points = current_user.number_of_due_points
      
      if @mode == 'learning'
        
        point_ids = skills.map{|skill| skill[0]}.uniq
        
        @points = Point.get_by_ids(point_ids)              
        
      else
        
        @points = current_user.load_points_by_skills(skills)
      
      end
      
      render template: "reviews/init_review.json"
      
    else
      
      render json: {}, status: :conflict 
      
    end
    
  end
  
  def load_points_of_lesson_for_previewing
    
    @around_levels = current_user.reload.level.around_levels
      
    @number_of_learnt_points = current_user.reviews.size
    
    @number_of_due_points = current_user.number_of_due_points
    
    @mode = 'learning'
    
    @points = Point.where(lesson_id: params[:lesson_id], is_private: false).where(["is_valid = ? OR is_supporting = ?", true, true])
    
    render template: "reviews/init_review.json"
    
  end
  
  #def today_reviewed_skills_exist
  #  if current_user.today_reviewed_skills_exist?(params[:point_ids])
  #    render json: {exist: true}
  #  else
  #    render json: {exist: false}
  #  end
  #end
    
  private
    
  def get_points_to_review
    current_user.points_for_review(Constants.number_of_skills_for_reviewing)
  end
  
  def get_new_points_to_learn
    current_user.new_points_to_learn(Constants.number_of_new_points_to_learn)
  end
  
  def get_points_to_review_early
    current_user.points_for_review_early(Constants.number_of_skills_for_reviewing)
  end
  
end