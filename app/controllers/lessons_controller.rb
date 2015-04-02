class LessonsController < ApplicationController
    
  def index
    
    lessons = current_user.previous_active_lessons.includes(:level).order('levels.number, lessons.position')
    
    @levels = group_lessons_in_levels(lessons)
    
  end

  def show
    
    @lesson = Lesson.find params[:id]
    
    @points = @lesson.points.includes(:main_example).order('position ASC')
    
    @questions = Question.for_lesson_test(@lesson).includes(:answers).includes(:grammar_point).includes(:right_answer_explanation).to_a
    
  end
    
  private
    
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
