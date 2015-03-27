class LessonsController < ApplicationController
    
  def index
    
    lessons = current_user.previous_active_lessons.includes(:level).order('levels.number, lessons.position')
    
    @levels = group_lessons_in_levels(lessons)
    
  end

  def show
    
    @lesson = Lesson.find params[:id]    
    
    @points = @lesson.points.includes(:main_example).order('position ASC')
    
    @questions = Question.for_lesson_test(@lesson).includes(:answers).includes(:point => :main_example).includes(:right_answer_explanation).to_a
    
  end
    
  private
  
  def group_lesson_points_in_categories(lesson)
    
    points = []
    
    lesson.points.order('position ASC').includes(:category, :main_example).each do |point|
      
      group = points.detect {|g| g[0].id == point.category_id }
      
      if group
        group[1] << point
      else
        points << [point.category, [point] ]
      end
      
    end
    
    points.group_by{ |category, pts| category.position }
    
    points
    
  end
  
  def group_lessons_in_levels(lessons)      
    
    levels = []
    
    lessons.each  do |lesson|
      
      group = levels.detect {|g| g[0].id == lesson.level_id }
      
      if group
        group[1] << lesson
      else
        levels << [lesson.level, [lesson] ]
      end
      
    end
    
    levels
    
  end
 
end
