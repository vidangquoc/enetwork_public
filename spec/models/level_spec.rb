require 'spec_helper'

describe Level do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:level)
    end      
    
    it { should validate_presence_of(:name) }
    
    it { should validate_presence_of(:number) }       
    
    it { should validate_numericality_of(:number).only_integer }
    
    it { should validate_uniqueness_of(:number) }
    
    context 'number should be greater than 0' do
      
      level = FactoryGirl.create(:level)
      
      (0..-10).each do |number|
        level.number = number
        level.should_not be_valid
        level.errors.error_types[:number].should include?(:greater_than)
      end
      
    end        
    
  end  
  
  describe 'methods' do
    
    describe 'next' do
      
      before :each do
        Level.create_3
      end
      
      it 'returns the next level' do
        level = Level.first
        level.next.should == Level.second
      end
      
      it 'returns new if there is no next level' do
        level = Level.last
        level.next.should be_nil
      end
      
    end
    
    describe 'first_active_lesson' do
      
      it 'returns the first active lesson of the level' do
      
        level = Level.one
        
        @lesson1, @lesson2, @lesson3 = 3.Lessons.belongs_to([level])
        
        @lesson1.update_attribute :active, false
        
        @lesson2.move_to_bottom
        
        level.first_active_lesson.id.should be @lesson3.id
        
      end
      
    end
    
  end
  
end
