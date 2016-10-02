require 'spec_helper'

describe Authenticable do
  
  class Authentication
    include Authenticable
  end
  
  let(:authentication) { Authentication.new }
  subject { authentication }
  
  before :each do
    @user = FactoryGirl.create :user
    allow(authentication).to receive(:request).and_return(request)
  end

  describe "#current_user" do
    
    before do
      @token = @user.create_authentication_token
      request.headers["AUTH-USER-ID"] = @user.id
      request.headers["AUTH-TOKEN"] = @token
    end
    
    it "returns the user from the authorization header" do
      expect(authentication.current_user.id).to eql @user.id
    end
    
    it "returns nil if the authentication header is wrong" do
      request.headers["AUTH-TOKEN"] = "wrong_token"
      expect(authentication.current_user).to be nil
    end
    
  end
  
  describe "#sign_in" do
    
    context "signing in a registered user" do
      
      before :each do
        @auth_token = authentication.sign_in(@user)
      end
      
      it "creates an authentication token for the user" do
        auth_token = AuthenticationToken.find_by(user_id: @user.id) 
        expect(auth_token).not_to be nil
        expect(auth_token.user_type).to eq 'active'
      end
      
      it "sets current user" do
        expect(authentication.current_user.id).to be @user.id
      end
      
      it "returns the newly created authentication token" do
        expect(@user.find_auth_token(@auth_token).user_id).to eq @user.id
      end
      
    end
    
    context "signing in an anonymous user" do
      
      before :each do
        @user = User.new #user does not exist in database
        @auth_token = authentication.sign_in(@user)
      end
      
      it "creates an anonymous authentication token" do
        auth_token = AuthenticationToken.first 
        expect(auth_token).not_to be nil
        expect(auth_token.user_type).to eq 'anonymous'
      end
      
      it "sets current user to nil" do
        expect(authentication.current_user.id).to be nil
      end
      
      it "returns the newly created authentication token" do
        expect(@user.find_auth_token(@auth_token)).not_to be nil
      end
      
    end
    
  end
  
  describe "#signed_in?" do
    
    it "returns true if user has signed in" do
      authentication.sign_in(@user)
      expect(authentication.signed_in?).to be true
    end
    
    it "returns false if user has not signed in" do
      expect(authentication.signed_in?).to be false
    end
    
  end
  
  describe "#sign_out" do
    
    before :each do
      @auth_token = authentication.sign_in(@user)
      authentication.sign_out(@auth_token)
    end
    
    it "destroys the authetication token" do
      expect(@user.find_auth_token(@auth_token)).to be nil
    end
    
    it "sets current user to nil" do
      expect(authentication.current_user).to be nil
    end
    
  end
  
end

describe Authenticable, type: :controller do

  controller(BaseController) do
    
    include Authenticable
    
    def authentication_test
      authenticate
      render json: {}, status: :ok
    end
    
    def raise_an_error
      raise "This is an error"
    end
    
  end
  
  before do
    routes.draw do
      get 'authentication_test' => 'base#authentication_test'
      get 'raise_an_error' => 'base#raise_an_error'
    end
  end
  
  describe "#authenticate" do
    
    context "with a normal authentication token" do
    
      before :each do
        @user = FactoryGirl.create :user
        @token = @user.create_authentication_token
      end
      
      context "the authentication headers are not valid" do
      
        it "returns error message" do
          request.headers["AUTH-USER-ID"] = @user.id
          request.headers["AUTH-TOKEN"] = "wrong_token"
          get :authentication_test
          expect(json_response.message).to eql "Not authenticated!"
          should respond_with 401 
        end
        
      end
      
      context "the authentication headers are valid" do
        
        before :each do
          request.headers["AUTH-USER-ID"] = @user.id
          request.headers["AUTH-TOKEN"] = @token
        end
      
        it "lets the user in if the authentication header is correct" do
          get :authentication_test
          should respond_with 200
        end
        
        it "updates 'updated_at' attribute of the authentication token record" do
          auth_token = AuthenticationToken.first
          auth_token.update_attribute :updated_at, DateTime.now - 1.second
          old_updated_at = auth_token.updated_at
          get :authentication_test
          expect(auth_token.reload.updated_at).to be > old_updated_at
        end
        
      end
        
    end
  
    context "with an anonymous authentication token" do
    
      before :each do
        @user = User.new #anonymous user
        @token = @user.create_authentication_token
      end
      
      context "the authentication headers are not valid" do
      
        it "returns error message" do
          request.headers["AUTH-USER-ID"] = nil
          request.headers["AUTH-TOKEN"] = "wrong_token"
          get :authentication_test
          expect(json_response.message).to eql "Not authenticated!"
          should respond_with 401 
        end
        
      end
      
      context "the authentication headers are valid" do
        
        before :each do
          request.headers["AUTH-USER-ID"] = nil
          request.headers["AUTH-TOKEN"] = @token
        end
      
        it "returns error message" do
          get :authentication_test
          expect(json_response.message).to eql "Not authenticated!"
          should respond_with 401
        end
        
        it "updates 'updated_at' attribute of the authentication token record" do
          auth_token = AuthenticationToken.first
          auth_token.update_attribute :updated_at, DateTime.now - 1.second
          old_updated_at = auth_token.updated_at
          get :authentication_test
          expect(auth_token.reload.updated_at).to be > old_updated_at
        end
        
      end
      
    end
    
  end
  
  describe "handle_error" do
    
    it "returns right status code" do
    
      sign_in User.one
    
      get :raise_an_error
    
      should respond_with 500
      
      expect(json_response.message).to eq "This is an error"
    
    end
    
  end
  
end
