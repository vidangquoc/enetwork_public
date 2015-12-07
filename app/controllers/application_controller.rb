class ApplicationController < ActionController::Base
  respond_to :html, :json
  protect_from_forgery
  include ApplicationHelper
  include ApplicationOnepageHelper
  include SessionsHelper
  
end
