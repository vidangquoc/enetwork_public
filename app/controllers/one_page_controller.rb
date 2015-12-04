class OnePageController < ApplicationController
  skip_before_filter :authenticate
  def index
    render layout: 'application_onepage', template: 'one_page/layout'
  end
  def angular
    render layout: false
  end
end
