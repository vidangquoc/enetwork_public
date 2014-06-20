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
    
    describe 'highlight_new_words_in_content' do
      
      before :each do
        Point.has([{content: 'existed'}]).belongs_to(1.Lesson)
        @lesson = Lesson.one
      end
      
      it 'highlights new words' do
        @lesson.content= "existed new"
        @lesson.highlight_new_words_in_content.should eq "existed <b>new</b>"
      end
      
      it 'does not highlight existing words' do
        @lesson.content= "existed new"
        @lesson.highlight_new_words_in_content.should_not be include("<b>existed</b>")
      end
      
      it 'hightlight new words only once' do
        @lesson.content= "existed new new"
        @lesson.highlight_new_words_in_content.should eq "existed <b>new</b> new"
      end
      
      it 'does not highlight a new word within a word' do
        @lesson.content= "existed exist"
        @lesson.highlight_new_words_in_content.should_not eq "<b>exist</b>ed exist"
      end
      
    end
    
  end
  
  
end
