load 'deploy/assets'
require "rvm/capistrano"
require "delayed/recipes"

set :rails_env, "production" #added for delayed job

set :application, "enetwork"

set :repository,  "file:///home/vidaica/workspace/deployed_projects/repositories/enetwork_public"

set :scm, :git

set :deploy_to, "/home/vidaica/workspace/deployed_projects/enetwork_public"

#set :keep_releases, 3

default_run_options[:pty] = true # ensure any needed password prompts from SSH show up in your terminal so you can handle them.

role :app, "localhost"
role :web, "localhost"
role :db, "localhost", :primary => true

role :delayed_job, 'localhost'
set :delayed_job_server_role, :delayed_job #default delayed_job role is :app

#set :user, 'vidaica' # If you log into your server with a different user name than you are logged into your local machine with
set :use_sudo, false

after "deploy:setup", "deploy_custom:after_setup"
after "deploy:update", "deploy_custom:symlink_config_files"
after "deploy:restart", "deploy:cleanup"

after "deploy:stop",    "delayed_job:stop"
after "deploy:start",   "delayed_job:start"
after "deploy:restart", "delayed_job:restart"

namespace :deploy do
  
  task :start do ; end
  
  task :stop do ; end
  
  desc "Restart Passenger app"
  task :restart, :roles => :app, :except => { :no_release => true } do
    run "#{try_sudo} touch #{File.join(current_path,'tmp','restart.txt')}"
  end  
    
end

namespace :deploy_custom do
    
  desc "Symlink shared config files"
  task :symlink_config_files do
    
    run "#{ try_sudo } rm #{ current_path }/config/database.yml"
    run "#{ try_sudo } ln -s #{ deploy_to }/shared/config/database.yml #{ current_path }/config/database.yml"
    
  end
  
  desc "Run after deploy:setup"  
  task :after_setup do
    deploy_custom.create_configuration_folder    
    deploy_custom.upload_database_configuration
  end
  
  desc "Create configuration folder"
  task :create_configuration_folder do
    
    run "#{ try_sudo } mkdir #{ deploy_to }/shared/config"
    
  end
    
  desc "Upload live database configuration file"
  task :upload_database_configuration do
    
    upload(File.expand_path('config/live_database.yml'), "#{ deploy_to }/shared/config/database.yml")
    
  end
  
end

