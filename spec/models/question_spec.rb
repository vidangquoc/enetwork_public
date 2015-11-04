require 'spec_helper'

describe Question do
  
  before :each do
    allow(Network::WordPronunciation).to receive(:fetch_for).and_return({possible_pronunciations: [], valid_pronunciation: nil});
  end
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:question)
    end      
    
    it { should validate_presence_of(:content) }
    
    it { should validate_presence_of(:point_id) }       
  
  end  
  
  describe 'methods' do
          
    describe 'for_lesson_test method' do
      
      context 'lesson has less points than defined max number of questions' do
      
        it "takes the right number of valid questions from the passed-in lesson" do
          
          CONSTANTS['max_questions_for_lesson_test'] = 20
          
          2.Lessons.each_has_25_points(:assoc).each_has_2_questions(:assoc).each_has_2_answers         
          Question.all.each do |question|
            question.right_answer = question.answers.sample
            question.save
          end
          
          @lesson = Lesson.second
          
          @questions = Question.for_lesson_test(@lesson)
                                 
          expect(@questions.count).to be CONSTANTS['max_questions_for_lesson_test']
          
          expect(( @questions.map(&:id) & @lesson.questions.map(&:id) ).count).to be CONSTANTS['max_questions_for_lesson_test']
          
          expect(@questions.select {|question| question.is_valid }.count).to be CONSTANTS['max_questions_for_lesson_test']
          
        end            
        
      end
      
      context 'lesson has less points than defined max number of questions' do
              
        it "takes a number of valid questions, total count of which is equal to the number of points the passed-in lesson has" do
          
          CONSTANTS['max_questions_for_lesson_test'] = 20
          
          2.Lessons.each_has_15_points(:assoc).each_has_2_questions(:assoc).each_has_2_answers
          
          Question.all.each do |question|
            question.right_answer = question.answers.sample
            question.save
          end
          
          @lesson = Lesson.second
          
          @questions = Question.for_lesson_test(@lesson)
                               
          expect(@questions.count).to be @lesson.points.size
          
          expect(( @questions.map(&:id) & @lesson.questions.map(&:id) ).count).to be @lesson.points.size
          
          expect(@questions.select {|question| question.is_valid }.count).to be @lesson.points.size
          
        end
        
      end
     
    end
    
    describe 'is_right?' do
      
      before :each do
        @question = Question.one
        @right_answer, @wrong_answer = @question.has_2_answers(:assoc)        
        @question.right_answer = @right_answer
        @question.save
      end
      
      it 'returns true if the answer is the right answer of the parent point' do       
        expect(@right_answer.is_right).to be true
      end
      
      it 'returns false if the answer is not the right answer of the parent point' do        
        expect(@wrong_answer.is_right).to be false
      end
      
    end
    
    describe 'is_right=' do
      
      before :each do
        @question = Question.one
        @answer = @question.has_1_answers(:assoc).first
        @answer.is_right = true
        @answer.save
      end
      
      it 'makes the answer to be the right answer of parent question if the passed-in argument is true' do      
        expect(@question.reload.right_answer_id).to be @answer.id
      end
      
      it 'does not turn the right answer to become a wrong answer if the passed-in argument is false' do        
        @answer.is_right = false
        @answer.save
        expect(@question.reload.right_answer_id).to be @answer.id
      end
      
    end
    
    describe 'random_wrong_answer method' do
      
      before :each do
        @question = Question.one
        @question.has_4_answers
      end
      
      it 'returns a wrong answer' do       
        @question.right_answer = @question.answers.sample
        wrong_answer = @question.random_wrong_answer
        expect(wrong_answer.is_right).to be false
      end
      
      it 'returns a wrong answer randomly' do
        indexes = []
        
        20.times do
          wrong_answer = @question.random_wrong_answer
          @question.answers.each_with_index do |answer, index|
            indexes << index if answer.id == wrong_answer.id
          end
        end
        
        expect(indexes.uniq.sort).to eq [0,1,2,3]
      end
      
    end
    
    describe 'update_validity method' do
      
      it 'update is_valid attribute to true if question has a right answer' do
        question = Question.one        
        question.right_answer = Answer.one
        expect{ question.update_validity }.to change(question, :is_valid).from(false).to(true)
      end
      
      it 'update is_valid attribute to false if question does not have a right answer' do
        question = Question.one(:factory => :valid_question).has_2_answers
        expect{ question.update_validity }.to change(question, :is_valid).from(true).to(false)
      end
      
      it "triggers parent point to update it's validity" do
        point = Point.one
        question = Question.one(:factory => :valid_question).belongs_to(point)
        expect_any_instance_of(Point).to receive(:update_validity)
        question.update_validity
      end
      
    end
    
  end
  
  describe 'callbacks' do
    
    context 'after destroy' do
      
      it "tells parent point to update it's validity" do
        point = Point.one
        question1, question2 = point.has_2_questions(:assoc)
        expect_any_instance_of(Point).to receive(:update_validity)
        question1.destroy
      end
      
    end
    
    context 'right_answer changes' do
      
      it "update it's validity" do
        question = Question.one
        answer = Answer.one
        question.right_answer = answer
        expect_any_instance_of(Question).to receive(:update_validity)
        question.save
      end
      
    end
    
  end
  
end
