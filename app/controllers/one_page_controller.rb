class OnePageController < ApplicationController
  
  force_ssl if: :ssl_configured?
  skip_before_filter :authenticate
  caches_page :index
  
  def index
    render layout: false, template: 'one_page/layout'
  end
  
  private
  
  def ssl_configured?
    Rails.env.production?
  end
  
end
