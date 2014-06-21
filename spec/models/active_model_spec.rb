require 'spec_helper'
require Rails.root.join 'lib', 'extensions', 'active_model.rb'

describe ActiveModel::Errors do
  
  before :each do         
    @errors = ActiveModel::Errors.new(User.new)
    @errors.add :email, :presence, :message => 'must be present'
    @errors.add :email, :valid, :message => 'require a valid email'
    @errors.add :first_name, :notblank, :message =>'should not blank'
    @errors.add :first_name, :nospace, :message =>'not contain space'
  end
  
  describe 'add method' do
         
    it 'should save error type' do      
      @errors.error_types.should == {:email => [:presence, :valid], :first_name => [:notblank, :nospace]}
    end
                
  end
  
  describe 'clear method' do
    
    it 'should clear types' do
      @errors.clear
      @errors.error_types.should be_empty
    end
    
  end
  
  describe 'to_hash_with_types method' do
    
    it 'should return a hash with error type as key' do
      expected = {}
      expected[:email] = {:presence => 'must be present', :valid => 'require a valid email'}
      expected[:first_name] = {:notblank => 'should not blank', :nospace => 'not contain space'} 
      @errors.to_hash_with_types.should == expected         
    end
    
    it 'should return an empty hash if no error exists' do
      @errors.clear
      @errors.to_hash_with_types.should == {} 
    end
    
  end
  
  describe 'first_error method' do
        
    it 'should return the first error according to orders of searched attributes' do      
      @errors.first_error([:email, :first_name]).should == ActiveModel::ErrorMessage.new(:email, :presence, 'must be present')           
      @errors.first_error([:first_name, :email]).should == ActiveModel::ErrorMessage.new(:first_name, :notblank, 'should not blank')
    end
    
    it 'should return nil if no error exists for searched attributes ' do
      @errors.first_error([:middle_name, :last_name]).should be_nil      
    end
    
    it 'should return the first error if searched attributes are not provided' do
      @errors.first_error.should == ActiveModel::ErrorMessage.new(:email, :presence, 'must be present') 
    end
    
    it 'should return nil if no error exists' do
      @errors.clear
      @errors.first_error.should be_nil      
    end
       
  end
   
end

 
describe ActiveModel::ErrorMessage do
  
  describe '== method' do
    
    it 'should return true if two objects have the same attribute, type, and message' do
      message = ActiveModel::ErrorMessage.new :email, :presence, 'not blank'
      message.should == ActiveModel::ErrorMessage.new(:email, :presence, 'not blank')
    end
  
  end

end