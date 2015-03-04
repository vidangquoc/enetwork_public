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
        @lesson.highlight_new_words_in_content.should eq "existed <i><b>new</b></i>"
      end
      
      it 'highlights new words case-insensitively' do
        @lesson.content= "existed NeW"
        @lesson.highlight_new_words_in_content.should eq "existed <i><b>NeW</b></i>"
      end
      
      it 'does not highlight existing words' do
        @lesson.content= "existed new"
        @lesson.highlight_new_words_in_content.should_not be include("<i><b>existed</b></i>")
      end
      
      it 'hightlights new words only once' do
        @lesson.content= "existed new new"
        @lesson.highlight_new_words_in_content.should eq "existed <i><b>new</b></i> new"
      end
      
      it 'hightlights new words only once incasitively' do
        @lesson.content= "existed new New"
        @lesson.highlight_new_words_in_content.should eq "existed <i><b>new</b></i> New"
      end
      
      it 'does not highlight a new word within a word' do
        @lesson.content= "existed exist"
        @lesson.highlight_new_words_in_content.should_not eq "<i><b>exist</b></i>ed exist"
      end
      
      it 'keeps word with non-ascii characters unchanged' do
        @lesson.content= "specialà"
        @lesson.highlight_new_words_in_content.should eq @lesson.content
      end
      
      it 'highlights word followed by html tags properly' do
        @lesson.content= "new</strong>"
        @lesson.highlight_new_words_in_content.should eq "<i><b>new</b></i></strong>"
      end
      
      it 'highlights word preceded by html tags properly' do
        @lesson.content= "<strong>new"
        @lesson.highlight_new_words_in_content.should eq "<strong><i><b>new</b></i>"
      end
      
      it 'does not highlight html tags' do
        @lesson.content= "<strong> strong"
        @lesson.highlight_new_words_in_content.should eq "<strong> <i><b>strong</b></i>"
      end
      
      it 'does not highlight the plural form of a noun if the noun has already existed in the database' do
        FactoryGirl.create :point, content: 'cat'
        @lesson.content='cats'
        expect(@lesson.highlight_new_words_in_content).to eq "cats"
      end
      
      it 'hightlights only the first occurrence of a noun despite its singular/plural form' do
        @lesson.content = "cat cats"
        expect(@lesson.highlight_new_words_in_content).to eq "<i><b>cat</b></i> cats"
      end
      
    end
    
  end
  
  
end
