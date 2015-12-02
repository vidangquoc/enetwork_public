class ApplicationController < ActionController::Base
  respond_to :html, :json
  protect_from_forgery
  include ApplicationHelper
  include ApplicationOnepageHelper
  include SessionsHelper
  
  before_filter :authenticate, :prepend_view_paths
  
  private
  
  def prepend_view_paths
    prepend_view_path "app/assets/templates"
  end
   
end
