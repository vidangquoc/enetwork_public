require 'spec_helper'

describe 'String' do
  
  describe 'parse_date method' do
    
    it 'returns a Date object given a valid date string' do
      
      'none'.parse_date == nil           
      
      'today'.parse_date.should == Date.today
      
      "20/1/2012".parse_date.should == Date.new(2012, 1, 20)
      
      "2 days from now".parse_date.should == Date.today + 2.days
      
      "2 days from today".parse_date.should == Date.today + 2.days
      
      "2 months from now".parse_date.should == Date.today + 2.months
      
      "2 days ago".parse_date.should == Date.today - 2.days
      
      "2 months ago".parse_date.should == Date.today - 2.months
      
      "the day after tomorrow".parse_date.should == Date.today + 2.days
      
    end
    
    it 'ignore extra spaces' do
      "the  day  after  tomorrow".parse_date.should == Date.today + 2.days
      "2   days   ago".parse_date.should == Date.today - 2.days
    end
    
  end
  
  describe 'digits_to_ascii_characters' do
    
    it 'converts string of digits to equivalent string of ascii characters' do
      
      "0123456789".to_ascii_characters.should == 'abcdefghij'
      
      "0246813579".to_ascii_characters.should == 'acegibdfhj'
      
    end
    
  end
  
end