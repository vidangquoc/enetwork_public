require 'spec_helper'

describe GrammarPoint do
  
  describe "Validations" do
    
    subject {FactoryGirl.build :grammar_point}
    
    it 'should create a new instance given valid attributes' do
      FactoryGirl.create(:grammar_point)
    end
    
    it { should validate_presence_of(:lesson_id) }
    
    it { should validate_presence_of(:content) }
    
  end  
  
end
