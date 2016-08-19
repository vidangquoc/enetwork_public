module Api
  
  class BaseController < ActionController::Base
    
    respond_to :json
    
    protect_from_forgery with: :null_session
    
    before_filter :authenticate
    
    include Authenticable
    
  end
   
end
