module Api;module V1000
  
  class ReviewsController < BaseController
        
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
      
      render template: "api/reviews/init_review.json"
      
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
        
        learning_data = reminded_times.map do |item|
          {
            point_id:         item['point_id'],
            skill_symbol:     item['skill_symbol'].to_sym,
            reminded_times:   item['reminded_times'].to_i,
            is_mastered:      item['is_mastered']
          }
        end
        
        @number_of_due_points = 0
        @process_review_result = current_user.put_points_to_bag(learning_data)
        @number_of_learnt_points = learning_data.map{|item| item[:point_id]}.uniq.count
        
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
      
      render template: "api/reviews/process_review.json"
    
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
        
        render template: "api/reviews/init_review.json"
        
      else
        
        render json: {}, status: :conflict 
        
      end
      
    end
    
    def load_points_of_lesson_for_previewing
      
      @around_levels = current_user.reload.level.around_levels
        
      @number_of_learnt_points = current_user.reviews.size
      
      @number_of_due_points = current_user.number_of_due_points
      
      @mode = 'learning'
      
      #@points = Point.where(lesson_id: params[:lesson_id], is_private: false)
      #                .where(["is_valid = ? OR is_supporting = ?", true, true])
      
      @points = Point.where(lesson_id: params[:lesson_id]).limit(2)
                      
      if !params[:limit].nil?
        @points = @points.limit(params[:limit].to_i)  
      end
      
      render template: "api/reviews/init_review.json"
      
    end
      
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
  
end;end