class LessonsController < ApplicationController
  
  skip_before_filter :authenticate, :only => [:show]
  
  def index    
    @lessons = Lesson.where(['level_id <= ?', current_user.level.id])
  end

  def show
    
    @lesson = Lesson.find params[:id]    
    
    @points = group_lesson_points_in_categories(@lesson)
    
  end
    
  private
  
  def group_lesson_points_in_categories(lesson)
    
    points = []
    
    lesson.points.includes(:category, :main_example).each do |point|
      
      group = points.detect {|group| group[0].id == point.category_id }
      
      if group
        group[1] << point
      else
        points << [point.category, [point] ]
      end
      
    end
    
    points.group_by{ |category, pts| category.position }
    
    points
    
  end
 
end
