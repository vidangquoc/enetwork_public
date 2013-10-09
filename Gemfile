source 'https://rubygems.org'

gem 'rails'

gem 'rubyzip', '0.9.9'
gem 'mysql2'
gem 'jquery-rails'
gem 'haml-rails'
gem 'simple_form', :git => 'git://github.com/plataformatec/simple_form.git'
gem 'mail'
gem "omnicontacts"
gem 'delayed_job_active_record'
gem "daemons"
gem 'activerecord-import' # for bulk database insertion
gem 'json'
gem 'soundmanager2-rails' # for playing audio on web
gem "twitter-bootstrap-rails"

#gem 'kaminari'
gem 'acts_as_list'
gem "cancan"

gem 'sass-rails'
gem 'coffee-rails'
gem 'uglifier'
gem "therubyracer"
gem "less-rails" #Sprockets (what Rails 3.1 uses for its asset pipeline) supports LESS
  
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
  gem "db_context", :git => 'git@github.com:vidaica/db_context.git'
end
