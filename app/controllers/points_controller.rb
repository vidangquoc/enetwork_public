class PointsController < ApplicationController
  skip_before_filter :authenticate, :only => [:example]
  def example
    respond_to do |format|
      format.js {render :json => Point.find(params[:id]).random_example() }
    end  
  end
end
