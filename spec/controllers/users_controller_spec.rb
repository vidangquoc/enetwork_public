require 'spec_helper'

describe UsersController do

  describe "GET 'new'" do
    it "returns http success" do
      get 'new'
      response.should be_success
    end

    it 'should have the right title' do
      pending
      get 'new'
      response.should have_selector 'title', :content => 'Sign up'
    end
    
    it 'should reject signin user' do
      pending
      user = test_sign_in FactoryGirl.create(:user)
      get :new
      response.should redirect_to root_path
    end

  end

end
