require 'spec_helper'

describe Lesson do
  
  describe 'validations' do
    
    subject do
      FactoryGirl.create :lesson
    end      
    
    it { should validate_presence_of :name }
    
    it { should validate_presence_of :content }
    
    it { should validate_presence_of :level_id }
    
  end  
  
  
end
