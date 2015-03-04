require 'spec_helper'

describe TakenTest do
 
  describe 'methods' do
    
    describe 'items_from_questions' do
      it 'initializes items from passed questions' do
        #set context
        Question.create_10
        passed_questions = Question.all.sample(3)
        test = TakenTest.create
        test.items_from_questions(passed_questions)
        #assertion
        expect(test.items.map(&:question_id).sort).to eq passed_questions.map(&:id).sort
      end
    end      
    
    describe 'passed?' do
      
      before :each do        
        1.Lesson.has_5_points(:assoc).each_has_2_questions(:assoc).each_has_2_answers       
        Question.all.each {|question|
          question.right_answer = question.answers.sample
          question.save
        }
        user = User.one.belongs_to_current_lesson(Lesson.first)
        @test = TakenTest.create user_id: user.id
        @test.items_from_questions Question.for_lesson_test(user.current_lesson)
        @percent_to_pass = CONSTANTS['lesson_test_passing_percent']
      end
      
      it 'return true with right percent of correct answers' do
        
        items = @test.items.includes(:question=>:answers).to_a
        items_with_right_answer = items.sample( ( @test.items.size*@percent_to_pass.fdiv(100) ).ceil )
        items_with_wrong_answer = items - items_with_right_answer
               
        items_with_right_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.right_answer.id)
        end
        
        items_with_wrong_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.random_wrong_answer.id)
        end
        
        expect(@test.passed?).to be true
        
      end
      
      it 'return false with wrong percent of correct answers' do
        
        items = @test.items.includes(:question=>:answers).to_a
        items_with_wrong_answer = items.sample( @test.items.size*(100 - @percent_to_pass)/100  + 1 )
        items_with_right_answer = items - items_with_wrong_answer
        
        items_with_wrong_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.random_wrong_answer.id)          
        end
        
        items_with_right_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.right_answer.id)          
        end
                
        expect(@test.passed?).to be false
        
      end
      
    end
    
    describe 'allowed_time' do
      
      it 'returns right number of minutes and seconds' do
        
        CONSTANTS['allowed_time_per_question'] = 45
        
        @test = TakenTest.one.has_3_items :factory => :taken_test_item
              
        expect(@test.allowed_time).to be 3*45
                      
      end
      
    end
    
  end
  
end
