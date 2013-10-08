require 'spec_helper'

describe PointsController do

  describe "GET 'example'" do
    it "returns http success" do
      get 'example'
      response.should be_success
    end
  end

end
