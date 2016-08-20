require 'spec_helper_1.0.0'

describe Api::UsersController do
  
  before(:each) {
    request.headers['API_VERSION'] = '1.0.0'
  }

  describe "GET #show" do
    
    before(:each) do
      @user = FactoryGirl.create :user
      sign_in(@user)
      get :show, id: @user.id, format: :json
    end

    it "returns the information about a user on a hash" do
      user_response = json_response
      expect(user_response.email).to eql @user.email
    end

    it { should respond_with 200 }
    
  end
  
end