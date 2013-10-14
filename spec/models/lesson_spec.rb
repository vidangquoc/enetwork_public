require 'spec_helper'

describe Lesson do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create :lesson
    end      
    
    it { should validate_presence_of :name }
    
    it { should validate_presence_of :content }
    
    it { should validate_presence_of :level_id }
    
  end
  
  describe 'methods' do
    
    describe 'next' do
      
      before :each do
        
        @level = Level.one
        
        @lesson1, @lesson2 = 2.Lessons.belongs_to([@level])        
        
      end
      
      it 'returns the next lesson of the same level' do
                             
        @lesson1.next.id.should be @lesson2.id
        
      end
      
      it "returns the first lesson of the next level if the lesson is the last lesson of it's level" do
              
        @level2 = Level.one
       
        2.Lessons.belongs_to([@level2])       
                
        @last_lesson_of_first_level = @level.lessons.last
        @first_lesson_of_the_second_level = @level2.lessons.last
        @first_lesson_of_the_second_level.move_to_top
        
        @last_lesson_of_first_level.next.id.should be @first_lesson_of_the_second_level.id
        
      end
      
      it "returns nil if the lesson is the last lesson of the last level" do
        
        @lesson2.next.should be nil
        
      end
      
    end
    
  end
  
  
end
