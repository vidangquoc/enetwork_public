class LogsController < ApplicationController
  
  def create
    
    AppLog.create(
      log_type: params[:type],
      content: params[:content]
    )
    
    render json: :ok
        
  end
    
end