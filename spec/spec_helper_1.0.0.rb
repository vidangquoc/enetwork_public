require 'spec_helper'

Spork.prefork do
  
  RSpec.configure do |config|
    config.before(:each, type: :controller) do
      api_header('1.0.0')
    end
  end
  
end