require 'spec_helper'

RSpec.describe CommonWord, type: :model do
  
  describe "validations" do
    it{should validate_presence_of :content}
  end
  
  describe "methods" do
    
    describe "parse_text" do
      
      it "extracts and stores words that do not exist in the database" do
        
        CommonWord.create! content: "existed"
        
        text = "not-existed existed"
        
        CommonWord.parse_text(text)
        
        expect(CommonWord.where(content: "existed").count).to be 1
        
        expect(CommonWord.where(content: "not-existed").count).to be 1
        
      end
      
      it "stores a new word with the line that contains the new word and two lines around it" do
        
        lines = ["some line", "previous line", "line containing new-word", "next line", "some other line"]
        
        text = lines.join("\n")
        
        CommonWord.parse_text(text)
        
        inserted_word = CommonWord.find_by content: "new-word"
        
        expect(inserted_word).not_to be nil
        
        expect(inserted_word.context).to match(/previous line/)
        
        expect(inserted_word.context).to match(/line containing new-word/)
        
        expect(inserted_word.context).to match(/next line/)
        
      end
      
    end
    
    describe "find_type_and_meaning" do
      
      before :each do
        @word = CommonWord.create! content: "international"
        @word.find_type_and_meaning
      end
      
      it "gets the right type" do
        expect(@word.word_type).to eq "adj"
      end
      
      it "gets the right meaning" do
        expect(@word.meaning).to match(/quốc tế/)
      end
      
    end
    
  end
  
end
