require 'spec_helper'

describe Sound do
  
  before :each do
        
    word_sound = File.open(Rails.root.join('spec','factories','sample_sounds','admiration.mp3'), 'rb'){ |io| io.read }
    phase_sound = File.open(Rails.root.join('spec','factories','sample_sounds','i_love_you.mp3'), 'rb'){ |io| io.read }
    
    allow(Network::TextToSpeech).to receive(:word_to_speech).and_return(word_sound)
    allow(Network::TextToSpeech).to receive(:phase_to_speech).and_return(phase_sound)
    
    allow(Network::WordPronunciation).to receive(:fetch_for).and_return({
                                                                          possible_pronunciations: ["proʊ", "pro 2"],
                                                                          valid_pronunciations: ["proʊ"]
                                                                        })
    
  end
  
  describe 'validations' do      
    
    it{ should validate_presence_of :for_content }
    
    it{ should validate_uniqueness_of :for_content }
    
  end
  
  describe 'methods' do
    
    describe 'fetch_data' do
      
      it 'updates fetched times' do
                                      
        sound = Sound.create(:for_content => 'word')
        expect{sound.fetch_data}.to change(sound, :fetched_times).by(1)
                        
      end          
      
      context 'sound of a word' do
                       
        let(:sound) {          
          Sound.create(:for_content => 'love')
        }
      
        context 'word is converted successfully to speech' do
          
          context 'word has only one sound' do
          
            it 'updates sound data and set fetched flag to true' do
                            
              sound.fetch_data
              expect(sound.mp3).not_to be_nil
              expect(sound.fetched?).to be true
              
            end
          
          end
          
          context 'word has two sounds' do
            
            before :each do
              
              allow(Network::TextToSpeech).to receive(:word_to_speech).and_return(['sound 1','sound 2']) # mimic a susscessful conversion of word to speech                           
              
            end
            
            it 'creates two other sounds and destroys itself' do                           
                         
              sound.fetch_data
              
              created_sounds = Sound.where( ['for_content IN (?)', ["#{sound.for_content}@1", "#{sound.for_content}@2"]] ).to_a
                                                                   
              expect(created_sounds.count).to be 2
              
              created_sounds.each do |created_sound|
                expect(created_sound).not_to be_nil
                expect(created_sound.mp3).not_to be nil
                expect(created_sound.fetched?).to be true
              end
              
              expect {sound.reload}.to raise_exception(ActiveRecord::RecordNotFound)
              
            end
            
            it 'updates sound data for points' do                          
              
              3.Points.each do |point|
                point.update_columns :content => sound.for_content
              end
              
              sound.fetch_data
              
              created_sounds = Sound.where( ['for_content IN (?)', ["#{sound.for_content}@1", "#{sound.for_content}@2"]] ).to_a                          
              
              Point.where(['content=?', sound.for_content]).each do |point|                               
                                
                expect(created_sounds.map(&:id)).to be_include(point.sound_id)
                expect(created_sounds.map(&:id)).to be_include(point.sound2_id)
                expect(point.sound_id).not_to be point.sound2_id
                expect(point.sound_verified).to be false
                                
              end
                                         
            end
            
          end
        
        end
        
        context 'word is not converted successfully to speech' do
          
          it 'does not update sound data and does not set fetched flag to true' do
            
            allow(Network::TextToSpeech).to receive(:word_to_speech).and_return(nil)
            
            sound = Sound.create(:for_content => 'love')
            sound.fetch_data
            expect(sound.mp3).to be_nil
            expect(sound.fetched?).to be false
            
          end
          
        end
        
      end
      
      context 'sound of a phase' do
        
        let(:sound) { Sound.create(:for_content => 'I am a phase') }
        
        context 'phase is converted successfully to speech' do
        
          it 'updates sound data and set fetched flag to true' do
                        
            sound.fetch_data
            expect(sound.mp3).not_to be_nil
            expect(sound.fetched?).to be true
            
          end
        
        end
        
        context 'phase is not converted successfully to speech' do
          
          it 'does not update sound data and does not set fetched flag to true' do
            
            allow(Network::TextToSpeech).to receive(:phase_to_speech).and_return(nil)
            
            sound.fetch_data
            expect(sound.mp3).to be_nil
            expect(sound.fetched?).to be false
            
          end
          
        end
      
      end
      
    end       
    
  end
  
  describe 'callbacks' do
    
    context 'after creating' do
      
      it 'fetchs sound data' do
        
        expect_any_instance_of(Sound).to receive(:fetch_data)
          
        Sound.one
        
      end
           
    end
    
    #context 'after updating' do
    #  
    #  it 'expires sound cache if sound data change' do
    #           
    #    sound = Sound.create(:for_content => 'love')
    #            
    #    expect(sound.mp3).not_to be nil
    #    
    #    cache_file_path = create_page_cache_for_sound(sound)
    #            
    #    sound.update_attribute :mp3, "new mp3 content"
    #            
    #    expect(File.exists? cache_file_path).to be false
    #                    
    #  end
    #        
    #end
    
  end
  
end

#def create_page_cache_for_sound(sound)
#  
#  cache_file_path = cache_file_path_for_sound(sound)
#         
#  FileUtils.mkdir_p File.dirname(cache_file_path)
#
#  File.open(cache_file_path, 'wb'){|file| file.write(sound.mp3)}
#  
#  cache_file_path
#  
#end
#
#def cache_file_path_for_sound(sound)
#  
#  cache_file_path = Rails.application.routes.url_helpers.url_for(
#                                                    controller: 'sounds',
#                                                    action: 'show',
#                                                    id: sound.id,
#                                                    version: sound.updated_at.to_i,
#                                                    format: 'mp3',
#                                                    only_path: true
#                                                    )
#        
#  cache_file_path = Rails.public_path.join( cache_file_path.sub(/^\//, '') ).to_s
#  
#  cache_file_path
#  
#end
