class BaseController < ActionController::Base
  
  rescue_from ::Exception, with: :handle_exception
  
  respond_to :json
  
  protect_from_forgery with: :null_session
  
  before_filter :authenticate
  
  include Authenticable
  
  private
  
  def handle_exception(ex)
    begin
      ExceptionNotifier.notify_exception(exception, :env => request.env, :data => {:message => "unable to create registed auth token"})
    rescue #ignore any exceptions caused by exception notifier
    end
    render json: {message: ex.message}, status: 500
  end
  
end
