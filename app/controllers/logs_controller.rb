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
    
    message = "Message: #{params[:message]}, URL: #{params[:page_url]}, Script Url: #{params[:script_url]}, Line Number: #{params[:line_number]}"
    
    AppLog.create(
      log_type: 'Javascript',
      message: message
    )
    
    render json: :ok
    
  end
  
end