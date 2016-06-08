require 'spec_helper'

describe ExampleAlternative do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:example_alternative)
    end      
    
    it { should validate_presence_of(:example_id) }
    
    it { should validate_presence_of(:content) }
        
  end
  
end
