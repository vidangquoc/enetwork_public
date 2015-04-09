require 'rails_helper'

RSpec.describe ComplimentsController, type: :controller do

  describe "GET #one" do
    it "returns http success" do
      get :one
      expect(response).to have_http_status(:success)
    end
  end

end
