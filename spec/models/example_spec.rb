require 'spec_helper'

describe Example do
  
  before :each do
    TTS::Engine.stub(:word_to_speech).and_return(nil)
    TTS::Engine.stub(:phase_to_speech).and_return(nil)
  end
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:example)
    end      
    
    it { should validate_presence_of(:content) }
    
    it { should validate_presence_of(:meaning) }
    
    it { should validate_presence_of(:point_id) }
        
  end
  
  describe 'methods' do
    
    describe 'find_sound' do
      
      before :each do
        @example = Example.one
      end
             
      it 'creates corresponding sound if none exists' do
        
        @example.find_sound
        @example.sound.should_not be nil
        @example.sound.for_content.should eq(example.content)
        
      end
      
      it 'connects to corresponding sound if one exists' do
                       
        sound = Sound.create!(:for_content => example.content)
        @example.find_sound
        @example.sound.id.should be sound.id
                
      end
      
    end
    
    describe 'is_main' do
      
      before :each do
        @point = Point.one
        @main_example, @none_main_example = @point.has_2_examples(:here)        
        @point.main_example = @main_example
        @point.save
      end
      
      it 'returns true if the answer is the right answer of the parent point' do       
        @main_example.is_main.should be true
      end
      
      it 'returns false if the answer is not the right answer of the parent point' do        
        @none_main_example.is_main.should be false
      end
      
    end
    
    #describe 'is_main=' do
    #  
    #  before :each do
    #    @point = Point.one
    #    @example = @point.has_1_examples(:here).first
    #    @example.is_main = true
    #    @example.save
    #  end
    #  
    #  it 'makes the answer to be the right answer of parent question if the passed-in argument is true' do      
    #    @point.reload.main_example_id.should be @example.id
    #  end
    #  
    #  it 'does not turn the right answer to become a wrong answer if the passed-in argument is false' do        
    #    @example.is_main = false
    #    @example.save
    #    @point.reload.main_example_id.should be @example.id
    #  end
    #  
    #end
    
    describe 'is_main=' do
          
      before :each do
        @point = Point.one.has_2_examples
        @example = FactoryGirl.build :example
        @example.point = @point
      end
      
      it 'makes the example to be the main example of parent point if the passed-in argument is true' do
                 
        @example.is_main = true
        @example.save
        
        @point.reload.main_example_id.should be @example.id
        
      end
      
      it 'does not makes the example to be the main example of parent point if the passed-in argument is false' do
               
        @example.is_main = false
        @example.save
        
        @point.reload.main_example_id.should_not be @example.id
        
      end
      
      it 'does not turn the main example to become a none-main example if the passed-in argument is false' do
        
        @example.is_main = true
        @example.save
        @point.reload.main_example_id.should be @example.id
        
        @example.is_main = false
        @example.save
        @point.reload.main_example_id.should be @example.id
        
      end
  
    end
    
  end
  
  describe 'callbacks' do
            
    before :each do      
      @point = Point.one
    end
    
    context 'after creating' do
           
      context 'first example' do
        
        it 'becomes the main example of the parent point' do
          
          @example = FactoryGirl.build :example                   
          @example.point = @point                
          @example.save                   
          @point.reload.main_example.id.should be example.id
                    
        end
        
      end
            
    end
        
    context 'after updating' do
      
      before :each do
        @example = Example.one
      end
                                    
      context 'content changes' do
                
        context 'main example' do
                  
          it 'triggers the example to find sound' do
            
            @example.point = @point
            @example.is_main = true
            @example.save
            
            Example.any_instance.should_receive(:find_sound)
            @example.content = 'new content'
            @example.save
            
          end
                         
        end
        
        context 'not a main example' do                  
                   
          it 'does not trigger the example to find sound' do
            
            Example.any_instance.should_not_receive(:find_sound)
            @example.content = 'new content'
            @example.save
            
          end
                         
        end
      
      end            
      
      context 'content unchanges' do
        
         it 'does not trigger the example to find sound' do
           
          @example.point = @point                
          @example.is_main = true
          @example.save
          
          Example.any_instance.should_not_receive(:find_sound)
          @example.meaning = 'new meaning'
          @example.save
          
        end
                 
      end
      
    end
    
    context 'after destroy' do
      
      it "tells parent point to update it's validity" do
        point = Point.one
        example1, example2 = point.has_2_examples(:here)
        Point.any_instance.should_receive(:update_validity)
        example1.destroy        
      end
      
    end
    
  end
  
end
