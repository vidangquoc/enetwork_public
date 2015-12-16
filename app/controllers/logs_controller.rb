class LogsController < ApplicationController
  
  def create
    
    AppLog.create(
      log_type: params[:type],
      content: params[:content],
      device: params[:device]
    )
    
    render json: :ok
        
  end
    
end