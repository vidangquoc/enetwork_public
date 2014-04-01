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
    
    describe 'the_grammar_point_with_the_less_examples' do
      
      before :each do
        
        Lesson.one.has_3_grammar_points(:here).each_has_3_examples
        
        @lesson = Lesson.one        
        @grammar_point_with_10_examples = GrammarPoint.one.has_10_examples
        @grammar_point_with_5_examples = GrammarPoint.one.has_5_examples
        @grammar_point_with_1_examples = GrammarPoint.one.has_1_examples
        
        [@grammar_point_with_10_examples, @grammar_point_with_5_examples, @grammar_point_with_1_examples].belongs_to([@lesson])
        
      end
      
      it 'gets the grammar point which has the less examples in the lesson' do                   
        @lesson.the_grammar_point_with_the_less_examples.id.should be @grammar_point_with_1_examples.id
      end
      
      it 'excludes the passed-in grammar point ids' do        
        @lesson.the_grammar_point_with_the_less_examples([@grammar_point_with_1_examples.id, @grammar_point_with_5_examples]).id.should be @grammar_point_with_10_examples.id
      end
      
      it 'get the grammar point which has the less examples if all grammar points in the lesson are excluded' do
        @external_grammar_point_with_1_example = GrammarPoint.one.has_1_examples
        @external_grammar_point_with_2_examples = GrammarPoint.one.has_2_examples
        all_examples_in_lesson = [@grammar_point_with_1_examples.id, @grammar_point_with_5_examples, @grammar_point_with_10_examples]
        @lesson.the_grammar_point_with_the_less_examples(all_examples_in_lesson).id.should be @external_grammar_point_with_1_example.id
      end
      
      it 'return nil if no grammar point is found' do
        GrammarPoint.destroy_all
        @lesson.the_grammar_point_with_the_less_examples.should be nil
      end
      
    end
    
  end
  
  
end
