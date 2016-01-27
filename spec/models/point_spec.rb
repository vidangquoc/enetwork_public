require 'spec_helper'

describe Point do
  
  before :each do
    allow(Network::TextToSpeech).to receive(:word_to_speech).and_return(nil)
    allow(Network::TextToSpeech).to receive(:phase_to_speech).and_return(nil)
    allow(Network::WordPronunciation).to receive(:fetch_for).and_return({possible_pronunciations: [], valid_pronunciation: nil});
  end
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:point)
    end      
    
    it { should validate_presence_of(:content) }
    
    it { should validate_presence_of(:lesson_id) }
    
    it { should validate_presence_of(:meaning) }
    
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
        
        expect(ids.uniq.sort).to eq point.examples.map(&:id).sort
        
      end
      
    end
    
    describe 'is_word?' do
      
      it "returns true if string contains only [a-z] characters, dashes or underscores" do
        
        ['a', 'word', 'a-word', 'a_word'].each do |string|
          expect(Point.is_word?(string)).to be true
        end
        
      end
      
      it 'returns false if string starts or ends with a dash or an underscore' do
        
        ['_word', '-word', 'word_', 'word-'].each do |string|
          expect(Point.is_word?(string)).to be false
        end  
        
      end
      
    end
    
    describe 'is_phase?' do
            
      it 'returns false if string is a word' do
        
        expect(Point.is_phase?('word')).to be false
        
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
        
        expect(@point.is_valid).to be false
        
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
    
    describe 'find_highest_lesson_in_points' do
      
      it "returns id of the highest lesson in points" do
        (lesson1, lesson2, lesson3 = 3.Lessons).serial_update(position: [1,2,3]).has_10_points
        point_ids = [lesson1.points.sample, lesson3.points.sample].map(&:id)
        expect(Point.find_highest_lesson_in_points(point_ids).id).to be lesson3.id
      end
      
    end
    
    describe 'Class#get_by_ids' do
      
      before :each do
        @p1, @p2, @p3, @p4 = 4.Points
      end
      
      it 'loads the right points' do
        
        points = Point.get_by_ids([@p1.id, @p3.id])
        
        expect(points.map(&:id)).to eq [@p1.id, @p3.id]
        
      end
      
      it 'returns points in the correct order' do
        
        points = Point.get_by_ids([@p4.id, @p2.id, @p3.id, @p1.id])
        
        expect(points.map(&:id)).to eq [@p4.id, @p2.id, @p3.id, @p1.id]
        
      end
      
    end
    
  end
  
  describe 'callbacks' do
    
    context 'after creating' do           
      
      let(:point){ FactoryGirl.build :point }
               
      it 'creates corresponding sound if none exists' do
        
        point.save
        expect(point.sound).not_to be_nil
        expect(point.sound.for_content).to eq(point.content)
        
      end
      
      it 'connects to corresponding sound if one exists' do
                       
        sound = Sound.create(:for_content => point.content)
        point.save
        expect(point.sound.id).to be sound.id
                
      end
      
      it 'searchs and connects to dual sounds' do
        
        sounds = [ Sound.create(:for_content => "#{point.content}@1"), Sound.create(:for_content => "#{point.content}@2") ]
        point.save
        
        expect(sounds.map(&:id)).to be_include(point.sound.id)
        expect(sounds.map(&:id)).to be_include(point.sound2.id)
        expect(point.sound_verified).to be false
        
      end
      
    end
    
    context 'after updating' do
      
      let(:point){ Point.one }
                         
      context 'content changes' do
               
        it 'creates corresponding sound for new content if none exists' do
          
          point.content = 'new content'
          point.save
          expect(point.sound).not_to be_nil
          expect(point.sound.for_content).to eq(point.content)
          
        end
        
        it 'connects to corresponding sound for new content if one exists' do
                         
          sound = Sound.create(:for_content => 'new content')
          point.content = 'new content'
          point.save
          expect(point.sound.id).to be sound.id
                  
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
          expect(point.sound.id).to be current_sound.id
          
        end
        
      end
      
      context 'main_example changes' do
        
        before :each do
          @point = Point.one
          @point.main_example = Example.one
        end
                          
        it "triggers new main example to find its' sound" do
                                          
          expect_any_instance_of(Example).to receive(:find_sound)
          @point.save
          
        end
        
        it "tells the point to update it's validity" do
                                         
          expect_any_instance_of(Point).to receive(:update_validity)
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
                   
          expect_any_instance_of(Example).not_to receive(:find_sound)
          @point.content = 'new_content'
          @point.save
          
        end
        
        it "does not tell the point to update it's validity" do
                                         
          expect_any_instance_of(Point).not_to receive(:update_validity)
          @point.content = 'new_content'
          @point.save
          
        end
        
      end
      
    end
    
  end
  
end
