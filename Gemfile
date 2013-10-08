source 'https://rubygems.org'

gem 'rails'

# Bundle edge Rails instead:
# gem 'rails', :git => 'git://github.com/rails/rails.git'

gem 'rubyzip', '0.9.9'

gem 'mysql2'
gem 'jquery-rails'
gem 'haml-rails'
gem 'simple_form', :git => 'git://github.com/plataformatec/simple_form.git'
gem 'mail'
#gem 'gmail_xoauth'
#gem 'omniauth'
#gem 'omniauth-google-oauth2'
gem "omnicontacts"
gem 'delayed_job_active_record'
#gem "daemons"
#gem 'redcarpet' # for markdown
#gem 'haml-contrib'
#gem 'redcloth-rails' #for textile
gem 'activerecord-import' # for bulk database insertion
#gem "default_value_for" # for setting default values
#gem 'jquery-tmpl-rails' # for jquery templating
gem 'json'
gem 'soundmanager2-rails' # for playing audio on web
gem "twitter-bootstrap-rails"


#FOR ADMIN
#gem "typus", :git => "git://github.com/fesplugas/typus.git", :branch => "3-2-stable"
#gem "typus", path: "../../typus"
#gem 'ckeditor-rails', :git => 'git://github.com/fesplugas/rails-ckeditor.git'
#gem 'kaminari'
gem 'acts_as_list'
gem "cancan"


# Gems used only for assets and not required
# in production environments by default.
#group :assets do
  gem 'sass-rails'
  gem 'coffee-rails'
  #gem "rails-ckeditor"
  # See https://github.com/sstephenson/execjs#readme for more supported runtimes
  # gem 'therubyracer', :platforms => :ruby

  gem 'uglifier'
  
  gem "therubyracer"
  gem "less-rails" #Sprockets (what Rails 3.1 uses for its asset pipeline) supports LESS
  
#end

# To use ActiveModel has_secure_password
# gem 'bcrypt-ruby', '~> 3.0.0'

# To use Jbuilder templates for JSON
# gem 'jbuilder'

# Use unicorn as the app server
# gem 'unicorn'

# Deploy with Capistrano
gem 'capistrano'
gem 'rvm-capistrano'

# To use debugger
# gem 'debugger'

group :test, :development do
  gem 'cucumber', '1.2.5'
  gem 'cucumber-rails', :require => false  
  gem 'parallel_tests' # run cucumber features accross multi cpu cores
  gem 'rspec-rails'
  gem 'shoulda-matchers'
  gem 'capybara'
  gem 'selenium-webdriver'
  gem "capybara-webkit" # for runing javasript test without opening a browser
  gem 'launchy'
  gem 'spork-rails'
  gem 'factory_girl_rails'
  gem 'database_cleaner'
  gem 'email_spec' # for testing email
  gem "action_mailer_cache_delivery" # for testing emails with Selenium
  gem 'faker'
  gem "thin"# fast ruby on rails server  
  gem "method_source" # to view method source code, example: ActiveRecord::Base.instance_method(:destroy).source.display
  #gem "activerecord-tableless" # for creating active record class without associated table
  #gem "db_context", :path => '../db_context'
  gem "db_context", :git => 'git@github.com:vidaica/db_context.git'
end
