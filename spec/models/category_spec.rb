require 'spec_helper'

describe Category do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create(:category)
    end      
    
    it { should validate_presence_of(:name) }       
    
  end 
  
end
