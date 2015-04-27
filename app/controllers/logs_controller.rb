class LogsController < ApplicationController
  skip_before_filter :authenticate
  
  def create
    
    if !Rails.env.production?
      
      Log.debug(params[:log_content])
      
      respond_to do |format|
        format.js { render json: {} }
      end
      
    end
    
  end
  
end