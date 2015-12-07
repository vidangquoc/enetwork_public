class LessonsController < ApplicationController
  
  skip_before_filter :authenticate, only: [:show, :vocabulary]
  
  def points
    @points = Lesson.find(1).points
  end
  
  def index
    
    lessons = current_user.previous_active_lessons.includes(:syllabus).order('syllabuses.syllabus_order, lessons.position')
    
    @syllabuses = group_lessons_in_syllabuses(lessons)
    
  end

  def show
    
    @lesson = Lesson.find params[:id]
    
    @points = @lesson.points.includes(:main_example).order('position ASC')
    
    @questions = Question.for_lesson_test(@lesson).includes(:answers).includes(:grammar_point).includes(:right_answer_explanation).to_a
    
    respond_to do |format|
      format.html
      format.json{
        @lesson.process_content_for_show
        render json: @lesson
      }
    end
    
  end
  
  def vocabulary
    
    @lesson = Lesson.find params[:id]
    
    @points = @lesson.points.includes(:main_example).order('position ASC')
    
    @questions = Question.for_lesson_test(@lesson).includes(:answers).includes(:grammar_point).includes(:right_answer_explanation).to_a
    
  end
  
  def learn_vocabulary
    
    @lesson = Lesson.find params[:id]
    
    @points = @lesson.points.includes(:main_example).order('position ASC')    
    
  end
  
  def exercise
    
    @lesson = Lesson.find params[:id]      
    
    @questions = Question.for_lesson_test(@lesson).includes(:answers).includes(:grammar_point).includes(:right_answer_explanation).to_a
    
  end
    
  private
    
  def group_lessons_in_syllabuses(lessons)
    
    syllabuses = []
    
    lessons.each  do |lesson|
      
      group = syllabuses.detect {|g| g[0].id == lesson.syllabus_id }
      
      if group
        group[1] << lesson
      else
        syllabuses << [lesson.syllabus, [lesson] ]
      end
      
    end
    
    syllabuses
    
  end
 
end
