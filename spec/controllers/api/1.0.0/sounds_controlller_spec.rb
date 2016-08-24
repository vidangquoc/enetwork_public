require 'spec_helper_1.0.0'

describe Api::SoundsController do
  
  describe "GET #show" do
    
    it "returns sound data" do
      
      sound = FactoryGirl.create :sound
      
      get :show, id: sound.id, version: sound.updated_at.to_i, format: 'mp3'
      
      should respond_with 200
      
      expect(response.body).to eq sound.mp3
      
    end
    
  end
  
end