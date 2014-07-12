require 'spec_helper'

describe Answer do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:answer)
    end      
    
    it { should validate_presence_of(:content) }      
    
    it { should validate_presence_of(:question_id) }
       
  end
  
  
  describe 'methods' do
    
    describe 'is_right' do
      
      before :each do
        @question = Question.one
        @right_answer, @not_right_answer = @question.has_2_answers(:assoc)        
        @question.right_answer = @right_answer
        @question.save
      end
      
      it 'returns true if the answer is the right answer of the parent point' do       
        @right_answer.is_right.should be true
      end
      
      it 'returns false if the answer is not the right answer of the parent point' do        
        @not_right_answer.is_right.should be false
      end
      
    end
    
    describe 'is_right=' do
          
      before :each do
        @question = Question.one
        @answer = FactoryGirl.build :answer
        @answer.question = @question
      end
      
      it 'makes the answer to be the right answer of parent question if the passed-in argument is true' do
                 
        @answer.is_right = true
        @answer.save
        
        @question.reload.right_answer_id.should be @answer.id
        
      end
      
      it 'does not makes the answer to be the right answer of parent question if the passed-in argument is false' do
               
        @answer.is_right = false
        @answer.save
        
        @question.reload.right_answer_id.should_not be @answer.id
        
      end
      
      it 'does not turn the right answer to become a wrong answer if the passed-in argument is false' do
        
        @answer.is_right = true
        @answer.save
        @question.reload.right_answer_id.should be @answer.id
        
        @answer.is_right = false
        @answer.save
        @question.reload.right_answer_id.should be @answer.id
        
      end
  
    end
    
  end
  
  
  describe 'callbacks' do
    
    context 'after destroy' do
      
      it "tells parent question to update it's validity" do
        question = Question.one
        answer1, answer2 = question.has_2_answers(:assoc)
        Question.any_instance.should_receive(:update_validity)
        answer1.destroy
      end
      
    end
    
  end
    
end
