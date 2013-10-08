require 'spec_helper'

describe TakenTestItem do  
  describe 'methods' do
    describe 'right?' do
      
      before :each do
        @question = Question.one
        @question.has_4_answers                       
        @question.right_answer = @question.answers.sample
        @question.save
               
        @test_item = TakenTestItem.create
        @test_item.question = @question
        @test_item.save
      end
      
      it 'returns true if it has a right chosen answer' do                      
        @test_item.chosen_answer = @question.right_answer
        @test_item.right?.should be_true
      end
      
      it 'returns false if it has a wrong chosen answer' do        
        @test_item.chosen_answer = @question.answers.where(['id != ?', @question.right_answer_id]).first
        @test_item.right?.should be_false
      end
      
    end
  end
end
