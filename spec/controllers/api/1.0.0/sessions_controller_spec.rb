require 'spec_helper'

describe Api::SessionsController do
  
  describe "POST #create" do

    before(:each) do
      @user = FactoryGirl.create :user, password: 'right_password'
    end

    context "when the credentials are correct" do

      it "returns the user record and the authentication token" do
        
        post :create, { user: { email: @user.email, password: "right_password" } }
        
        auth_token = AuthenticationToken.first
        response = json_response
        
        expect(response.user.id).to be @user.id
        expect(response.auth_token).to be auth_token.token
        
      end
  
      it "activates user if user has not been activated" do
        
        @user.update_attributes status: User::STATUSES.fetch(:not_confirmed), password: nil
        
        post :create, { user: { email: @user.email, password: "right_password" } }
        
        expect(@user.reload.status).to be User::STATUSES.fetch(:active)
        
      end
      
      it "accepts recorvering password" do
        
        recovering_password = 'recovering_pass'
        
        @user.set_recovering_password(recovering_password)
        
        post :create, { user: { email: @user.email, password: recovering_password } }
        
        auth_token = AuthenticationToken.first
        response = json_response
        
        expect(response.user.id).to be @user.id
        expect(response.auth_token).to be auth_token.token
        
      end

      it "returns success status code" do
        
        post :create, { user: { email: @user.email, password: "right_password" } }
        
        should respond_with 200
        
      end
      
    end

    context "when the credentials are incorrect" do

      before(:each) do
        post :create, { user: { email: @user.email, password: "wrong_password" } }
      end

      it "returns a json with an error message" do
        expect(json_response.message).not_to be nil
      end

      it { should respond_with 422 }
      
    end
    
    context "when user name or password is not provided" do
      
      it "returns an error message if password is not provided" do
        post :create, { user: { email: @user.email, password: "" } }
        expect(json_response.message).not_to be nil
        should respond_with 422
      end

      it "returns an error message if email is not provided" do
        post :create, { user: { email: "", password: "right_password" } }
        expect(json_response.message).not_to be nil
        should respond_with 422
      end
      
    end
    
  end
  
  describe "DELETE #destroy" do

    before(:each) do
      @user = FactoryGirl.create :user
      @token = AuthenticationToken.create_for_user(@user.id)
      delete :destroy, id: @token
    end
    
    it "destroys the authentication token" do
      expect(AuthenticationToken.find_by token: @token).to be nil
      should respond_with 204
    end

  end

end