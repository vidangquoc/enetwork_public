class PointsController < ApplicationController
  
  skip_before_filter :authenticate, :only => [:example]
  
  def example
    respond_to do |format|
      format.js {render :json => Point.find(params[:id]).random_example() }
    end  
  end
  
  def find_by_ids
    @points = Point.find_by_ids(params[:point_ids])
    render template: "points/load_points.json"
  end
  
end
