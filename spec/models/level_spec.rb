require 'spec_helper'

describe Level do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:level)
    end      
    
    it { should validate_presence_of(:name) }
    
    it { should validate_presence_of(:highest_score) }       
    
    it { should validate_numericality_of(:highest_score).only_integer }
    
    it { should validate_uniqueness_of(:highest_score) }
    
    context 'highest score should be greater than 0' do
      
      level = FactoryGirl.create(:level)
      
      (0..-1).each do |highest_score|
        level.highest_score = highest_score
        expect(level).not_to be_valid
        expect(level.errors.error_types[:highest_score]).to include?(:greater_than)
      end
      
    end        
    
  end
  
  describe 'methods' do
    
    describe "get_level_for_score" do
      
      before :each do
        @level1, @level2, @level3 = 3.Levels
      end
      
      it "returns the right level for the score" do        
        expect(Level.get_level_for_score(@level1.highest_score + 1).id).to be @level2.id
        expect(Level.get_level_for_score(@level2.highest_score).id).to be @level2.id
      end
      
      it "returns the last level if the score exceeds highest score of the last level" do
        expect(Level.get_level_for_score(@level3.highest_score + 1).id).to be @level3.id
      end
      
    end
    
  end
  
end
