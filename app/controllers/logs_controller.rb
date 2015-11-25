class LogsController < ApplicationController
  skip_before_filter :authenticate, except: [:log_javascript_error]
  
  def create
    
    if !Rails.env.production?
      
      Log.debug(params[:log_content])
      
      respond_to do |format|
        format.js { render json: {} }
      end
      
    end
    
  end
  
  def log_javascript_error
    
    JavascriptError.create(
      message: params[:message],
      page_url: params[:page_url],
      script_url: params[:script_url],
      line_number: params[:line_number]
    )
    
    render json: :ok
    
  end
  
end