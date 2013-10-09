set :application, "enetwork"

set :repository,  "git@bitbucket.org:vidaica/enetwork_public.git"

set :scm, :git

set :deploy_to, "/home/vidaica/workspace/deployed_projects/enetwork_public"

set :keep_releases, 3

default_run_options[:pty] = true # ensure any needed password prompts from SSH show up in your terminal so you can handle them.

role :app, "localhost"
role :web, "localhost"
role :db, "localhost", :primary => true

set :user, 'vidaica' # If you log into your server with a different user name than you are logged into your local machine with
set :use_sudo, false

after "deploy:setup", "deploy_custom:after_setup"
after "deploy:update", "deploy_custom:symlink_config_files"
after "deploy:restart", "deploy:cleanup"

namespace :deploy do
  
  task :start do ; end
  
  task :stop do ; end
  
  desc "Restart Passenger app"
  task :restart, :roles => :app, :except => { :no_release => true } do
    run "#{try_sudo} touch #{File.join(current_path,'tmp','restart.txt')}"
  end  
  
  namespace :assets do
    
    desc "Precompile assets locally and then rsync to app servers"
    
    task :precompile, :only => { :primary => true } do
      
      run_locally "bundle exec rake assets:precompile;"
      
      servers = find_servers :roles => [:app], :except => { :no_release => true }
      
      servers.each do |server|
        run_locally "rsync -av ./public/assets/ #{user}@#{server}:#{release_path}/public/assets/;"
      end
      
      run_locally "rm -rf public/assets"
      
    end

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
    deploy_custom.create_asset_manifest
    deploy_custom.upload_database_configuration
  end
  
  desc "Create configuration folder"
  task :create_configuration_folder do
    
    run "#{ try_sudo } mkdir #{ deploy_to }/shared/config"
    
  end
  
  desc "Create asset manifest file, hack for rails4"
  task :create_asset_manifest do
    
    run "#{ try_sudo } touch #{ deploy_to }/shared/config/manifest.yml"
    
  end
  
  desc "Upload live database configuration file"
  task :upload_database_configuration do
    
    upload(File.expand_path('config/live_database.yml'), "#{ deploy_to }/shared/config/database.yml")
    
  end
  
end

