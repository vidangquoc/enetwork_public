# Load the rails application
require File.expand_path('../application', __FILE__)

# Load constants
require_relative '../lib/constant_loader.rb'
Constants = ConstantLoader.load(File.expand_path('../constants.yml', __FILE__))

# Initialize the rails application
Enetwork::Application.initialize!
