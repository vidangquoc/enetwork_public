require 'spec_helper'

describe Question do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:question)
    end      
    
    it { should validate_presence_of(:content) }
    
    it { should validate_presence_of(:point_id) }       
  
  end  
  
  describe 'methods' do
    
    describe 'for_test method' do
      
      before :each do
        5.Levels.has_5_lessons(:here).has_60_points(:here).each_has_5_questions
        @total_number_of_questions = CONSTANTS['questions_for_test']['total']
        @percent_from_current_level = CONSTANTS['questions_for_test']['percent_from_current_level']
      end
      
      describe "user's current level is not the first or second level" do
      
        before :each do          
          @user = User.one.belongs_to Level.third
          @questions = Question.for_test(@user)          
        end
        
        it "takes right number of questions from user's current level" do              
          number_of_questions_from_current_level = ( @questions.map(&:id) & @user.current_questions.map(&:id) ).count        
          number_of_questions_from_current_level.should be_equal(@total_number_of_questions*@percent_from_current_level/100)
        end
        
        it "takes right number of questions from user's previous levels" do
          number_of_questions_from_previous_levels = ( @questions.map(&:id) & @user.previous_questions.map(&:id) ).count        
          number_of_questions_from_previous_levels.should be_equal(@total_number_of_questions*(100 - @percent_from_current_level)/100)
        end
     
      end 
      
      describe "user's current level is the first level" do
      
        it "takes 100% questions from first level" do
          
          Level.serial_update :number => [1,2,3,4,5]                 
          
          @user = User.one.belongs_to Level.first
          @questions = Question.for_test(@user)          
                    
          number_of_questions_from_current_level = ( @questions.map(&:id) & @user.current_questions.map(&:id) ).count
          number_of_questions_from_current_level.should == CONSTANTS['questions_for_test']['total']
          
        end
      
      end
      
      describe "user's current level is the second level" do
      
        it "takes 50% questions from the second level, %50 question from the first level" do
                             
          Level.serial_update :number => [1,2,3,4,5]
          @user = User.one.belongs_to Level.second
          @questions = Question.for_test(@user)
                    
          number_of_questions_from_current_level = ( @questions.map(&:id) & @user.current_questions.map(&:id) ).count
          number_of_questions_from_previous_level = ( @questions.map(&:id) & @user.previous_questions.map(&:id) ).count
          
          number_of_questions_from_current_level.should == @total_number_of_questions/2
          number_of_questions_from_previous_level.should == @total_number_of_questions/2
          
        end
      
      end
      
    end
    
    describe 'for_lesson_test method' do
      
      context 'lesson has less points than defined max number of questions' do
      
        it "takes the right number of valid questions from the passed-in lesson" do
          
          CONSTANTS['max_questions_for_lesson_test'] = 20
          
          2.Lessons.each_has_25_points(:here).each_has_2_questions(:here).each_has_2_answers         
          Question.all.each do |question|
            question.right_answer = question.answers.sample
            question.save
          end
          
          @lesson = Lesson.second
          
          @questions = Question.for_lesson_test(@lesson)
                                 
          @questions.count.should be CONSTANTS['max_questions_for_lesson_test']
          
          ( @questions.map(&:id) & @lesson.questions.map(&:id) ).count.should be CONSTANTS['max_questions_for_lesson_test']
          
          @questions.select {|question| question.is_valid }.count.should be CONSTANTS['max_questions_for_lesson_test']
          
        end            
        
      end
      
      context 'lesson has less points than defined max number of questions' do
              
        it "takes a number of valid questions, total count of which is equal to the number of points the passed-in lesson has" do
          
          CONSTANTS['max_questions_for_lesson_test'] = 20
          
          2.Lessons.each_has_15_points(:here).each_has_2_questions(:here).each_has_2_answers
          
          Question.all.each do |question|
            question.right_answer = question.answers.sample
            question.save
          end
          
          @lesson = Lesson.second
          
          @questions = Question.for_lesson_test(@lesson)
                               
          @questions.count.should be @lesson.points.size
          
          ( @questions.map(&:id) & @lesson.questions.map(&:id) ).count.should be @lesson.points.size
          
          @questions.select {|question| question.is_valid }.count.should be @lesson.points.size
          
        end
        
      end
     
    end
    
    describe 'is_right?' do
      
      before :each do
        @question = Question.one
        @right_answer, @wrong_answer = @question.has_2_answers(:here)        
        @question.right_answer = @right_answer
        @question.save
      end
      
      it 'returns true if the answer is the right answer of the parent point' do       
        @right_answer.is_right.should be true
      end
      
      it 'returns false if the answer is not the right answer of the parent point' do        
        @wrong_answer.is_right.should be false
      end
      
    end
    
    describe 'is_right=' do
      
      before :each do
        @question = Question.one
        @answer = @question.has_1_answers(:here).first
        @answer.is_right = true
        @answer.save
      end
      
      it 'makes the answer to be the right answer of parent question if the passed-in argument is true' do      
        @question.reload.right_answer_id.should be @answer.id
      end
      
      it 'does not turn the right answer to become a wrong answer if the passed-in argument is false' do        
        @answer.is_right = false
        @answer.save
        @question.reload.right_answer_id.should be @answer.id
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
        wrong_answer.is_right.should be_false
      end
      
      it 'returns a wrong answer randomly' do
        indexes = []
        
        20.times do
          wrong_answer = @question.random_wrong_answer
          @question.answers.each_with_index do |answer, index|
            indexes << index if answer.id == wrong_answer.id
          end
        end
        
        indexes.uniq.sort.should == [0,1,2,3]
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
        Point.any_instance.should_receive(:update_validity)
        question.update_validity
      end
      
    end
    
  end
  
  describe 'callbacks' do
    
    context 'after destroy' do
      
      it "tells parent point to update it's validity" do
        point = Point.one
        question1, question2 = point.has_2_questions(:here)
        Point.any_instance.should_receive(:update_validity)
        question1.destroy
      end
      
    end
    
    context 'right_answer changes' do
      
      it "update it's validity" do
        question = Question.one
        answer = Answer.one
        question.right_answer = answer
        Question.any_instance.should_receive(:update_validity)
        question.save
      end
      
    end
    
  end
  
end
