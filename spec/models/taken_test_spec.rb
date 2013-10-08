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
        test.items.map(&:question_id).sort.should == passed_questions.map(&:id).sort
      end
    end      
    
    describe 'passed?' do
      
      before :each do        
        5.Levels.has_5_lessons(:here).has_60_points(:here).each_has_4_questions(:here).each_has_4_answers       
        Question.all.each {|question|
          question.right_answer = question.answers.sample
          question.save
        }
        user = User.one.belongs_to Level.third
        @test = TakenTest.create user_id: user.id
        @test.items_from_questions Question.for_test(user)
        @percent_to_pass = CONSTANTS['questions_for_test']['passing_percent']
      end
      
      it 'return true with right percent of correct answers' do
        
        items = @test.items.includes(:question=>:answers).to_a
        items_with_right_answer = items.sample( @test.items.size*@percent_to_pass/100 )
        items_with_wrong_answer = items - items_with_right_answer
        
        items_with_right_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.right_answer.id)
        end
        
        items_with_wrong_answer.each do |item|
          item.update_attribute('chosen_answer_id', item.question.random_wrong_answer.id)
        end
        
        @test.passed?.should be_true
        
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
              
        @test.passed?.should be_false
        
      end
      
    end
    
  end
  
end
