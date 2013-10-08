require_relative '../spec_helper'

describe TTS::Engine do  
  
  describe 'word_to_speech method' do
    
    it 'returns audio string of the converted word' do
      
      result = TTS::Engine.word_to_speech('love')
      result.should be_a String
      result.should_not be_nil
      
    end
    
    it 'returns an array containing audio strings of the converted word if the word have two audio versions' do
      
      result = TTS::Engine.word_to_speech('desert')
      result.should be_an(Array)
      result.count.should be 2
      result[0].should be_a String
      result[0].should_not be_nil
      result[1].should be_a String
      result[1].should_not be_nil
      
    end
    
    it 'returns nil if the word has no audio version' do
      
      TTS::Engine.word_to_speech('not_a_word').should be_nil  
      
    end
    
  end
  
  describe 'phase_to_speech method' do
    
    it 'returns audio string of the converted phase' do
      
      result = TTS::Engine.phase_to_speech('I love you')
      result.should be_a String
      result.should_not be_nil
      
    end
    
  end  
  
end  