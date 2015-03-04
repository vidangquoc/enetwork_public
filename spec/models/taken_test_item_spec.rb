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
        expect(@test_item.right?).to be true
      end
      
      it 'returns false if it has a wrong chosen answer' do        
        @test_item.chosen_answer = @question.answers.where(['id != ?', @question.right_answer_id]).first
        expect(@test_item.right?).to be false
      end
      
      it 'returns false if it has no answer' do
        @test_item.chosen_answer = nil
        @test_item.save
        expect(@test_item.right?).to be false
      end
      
    end
  end
end
