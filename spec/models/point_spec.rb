require 'spec_helper'

describe Point do
  
  before :each do
    TTS::Engine.stub(:word_to_speech).and_return(nil)
    TTS::Engine.stub(:phase_to_speech).and_return(nil)
  end
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:point)
    end      
    
    it { should validate_presence_of(:content) }
    
    it { should validate_presence_of(:lesson_id) }
    
    it { should validate_presence_of(:meaning_in_english) }
    
    it { should validate_presence_of(:meaning) }
    
    it { should validate_presence_of(:category_id) }
    
    it { should validate_presence_of(:point_type) }
      
  end 
  
  describe 'methods' do
    
    describe 'random_example' do
      
      it 'takes an example randomly' do
        
        point = Point.one.has_3_examples
        
        ids = []
        
        30.times do
          ids << point.random_example.id
        end
        
        ids.uniq.sort.should == point.examples.map(&:id).sort
        
      end
      
    end
    
    describe 'is_word?' do
      
      it "returns true if string contains only [a-z] characters, dashes or underscores" do
        
        ['a', 'word', 'a-word', 'a_word'].each do |string|
          Point.is_word?(string).should be true
        end
        
      end
      
      it 'returns false if string starts or ends with a dash or an underscore' do
        
        ['_word', '-word', 'word_', 'word-'].each do |string|
          Point.is_word?(string).should be false
        end  
        
      end
      
    end
    
    describe 'is_phase?' do
      
      it 'calls to Point.is_word? under the hood' do
        
        Point.should_receive(:is_word?).with('word')
        
        Point.is_phase?('word')
        
      end
      
      it 'returns false if string is a word' do
        
        Point.is_phase?('word').should be false
        
      end
            
      
    end
    
    describe 'update_validity' do
            
      before :each do
        
        @point = Point.one
        
        @example = Example.one
        @example.point = @point
        @example.is_main = true
        @example.save        
        
        @question = Question.one
        @question.update_attribute :is_valid, true
        @question.belongs_to @point
        
        @point.is_valid.should be false
        
      end
      
      it 'updates is_valid attribute to true if point has a main example and at least one valid question' do
                                  
        expect{ @point.update_validity }.to change(@point, :is_valid).from(false).to(true)            
        
      end
      
      it 'updates is_valid attribute to false if point does not have a main example' do
        
        @point.update_attribute :main_example_id, 0
        
        expect{ @point.update_validity }.not_to change(@point, :is_valid)
        
      end
      
      it 'updates is_valid attribute to false if point does not have a valid question' do
        
        @question.update_attribute :is_valid, false
        
        expect{ @point.update_validity }.not_to change(@point, :is_valid)
        
      end
      
    end
    
  end
  
  describe 'callbacks' do
    
    context 'after creating' do           
      
      let(:point){ FactoryGirl.build :point }
               
      it 'creates corresponding sound if none exists' do
        
        point.save
        point.sound.should_not be_nil
        point.sound.for_content.should eq(point.content)
        
      end
      
      it 'connects to corresponding sound if one exists' do
                       
        sound = Sound.create(:for_content => point.content)
        point.save
        point.sound.id.should be sound.id
                
      end
      
      it 'searchs and connects to dual sounds' do
        
        sounds = [ Sound.create(:for_content => "#{point.content}@1"), Sound.create(:for_content => "#{point.content}@2") ]
        point.save
        
        sounds.map(&:id).should be_include(point.sound.id)
        sounds.map(&:id).should be_include(point.sound2.id)
        point.sound_verified.should be false
        
      end
      
    end
    
    context 'after updating' do
      
      let(:point){ Point.one }
                         
      context 'content changes' do
               
        it 'creates corresponding sound for new content if none exists' do
          
          point.content = 'new content'
          point.save
          point.sound.should_not be_nil
          point.sound.for_content.should eq(point.content)
          
        end
        
        it 'connects to corresponding sound for new content if one exists' do
                         
          sound = Sound.create(:for_content => 'new content')
          point.content = 'new content'
          point.save
          point.sound.id.should be sound.id
                  
        end
        
        it 'removes previous sound if no point refers to it' do
          
          previous_sound = point.sound
          point.content = 'new content'
          point.save
          
          expect{ previous_sound.reload }.to raise_exception()
          
        end
        
        it 'does not remove previous sound if there are still points refering to it' do
          
          previous_sound = point.sound
          
          another_point = Point.one
          another_point.update_attribute 'sound_id', previous_sound.id
          
          point.content = 'new content'
          point.save
          
          expect{ previous_sound.reload }.not_to raise_exception()
          
        end
      
      end
      
      context 'content unchanges' do
        
        it 'remains current sound' do
          
          current_sound = point.sound
          point.meaning_in_english = 'new explanation'
          point.save
          
          expect{ Sound.find(current_sound.id) }.not_to raise_exception()          
          point.sound.id.should be current_sound.id
          
        end
        
      end
      
      context 'main_example changes' do
        
        before :each do
          @point = Point.one
          @point.main_example = Example.one
        end
                          
        it "triggers new main example to find its' sound" do
                                          
          Example.any_instance.should_receive(:find_sound)
          @point.save
          
        end
        
        it "tells the point to update it's validity" do
                                         
          Point.any_instance.should_receive(:update_validity)
          @point.save
          
        end
        
      end
      
      context 'main_example unchanges' do
        
        before :each do
          @point = Point.one
          @point.main_example = Example.one
          @point.save
        end
        
        it "does not trigger existing main example to find its' sound" do
                   
          Example.any_instance.should_not_receive(:find_sound)
          @point.content = 'new_content'
          @point.save
          
        end
        
        it "does not tell the point to update it's validity" do
                                         
          Point.any_instance.should_not_receive(:update_validity)
          @point.content = 'new_content'
          @point.save
          
        end
        
      end
      
    end
    
  end
  
end
