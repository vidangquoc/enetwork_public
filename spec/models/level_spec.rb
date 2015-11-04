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
        expect(level).not_to be_valid
        expect(level.errors.error_types[:number]).to include?(:greater_than)
      end
      
    end        
    
  end        
  
end
