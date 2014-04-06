# Load the rails application
require_relative 'app_config.rb'

require File.expand_path('../application', __FILE__)

# Initialize the rails application
Enetwork::Application.initialize!
