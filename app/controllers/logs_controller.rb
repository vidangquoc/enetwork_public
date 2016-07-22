class LogsController < ApplicationController
  
  def create
    
    app_log = AppLog.new(
      log_type: params[:type],
      content: params[:content],
      device: params[:device]
    )
    
    app_log.save
    
    AdministratorMailer.delay.notify("New log from client", app_log.to_json)
    
    render json: :ok
        
  end
    
end