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
    
    describe 'next_active' do
      
      before :each do
        
        @level = Level.one
        
        @lesson1, @lesson2, @lesson3 = 3.Lessons.belongs_to([@level])
        
        @lesson2.update_attribute :active, false
        
      end
      
      it 'returns the next active lesson of the same level' do
                             
        @lesson1.next_active.id.should be @lesson3.id
        
      end
      
      it "returns the first active lesson of the next level if the lesson is the last active lesson of it's level" do
        
        @lesson3.update_attribute :active, false # to make lesson 1 is the last active lesson of the @level
         
        @level2 = Level.one
       
        3.Lessons.belongs_to([@level2])
                                      
        @first_active_lesson_of_the_second_level = @level2.lessons.active.last
        @first_active_lesson_of_the_second_level.move_to_top
        
        @lesson1.next_active.id.should be @first_active_lesson_of_the_second_level.id
        
      end
      
      it "returns nil if the lesson is the last active lesson of the last level" do
        
        @lesson3.next_active.should be nil
        
      end
      
    end      
    
  end
  
  
end
