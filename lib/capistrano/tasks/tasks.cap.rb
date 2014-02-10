namespace :deploy do
#
  desc 'Restart application'
  task :restart do
    on roles(:app), in: :sequence, wait: 5 do
      # Your restart mechanism here, for example:
      execute :touch, release_path.join('tmp/restart.txt')
    end
  end
#
#  after :publishing, :restart
#
#  after :restart, :clear_cache do
#    on roles(:web), in: :groups, limit: 3, wait: 10 do
#      # Here we can do anything such as:
#      # within release_path do
#      #   execute :rake, 'cache:clear'
#      # end
#    end
#  end
#
end

namespace :deploy_custom do
    
  desc "Symlink shared config files"
  task :symlink_config_files do    
    on roles(:web) do
      execute "rm #{ current_path }/config/database.yml"
      execute "ln -s #{ deploy_to }/shared/config/database.yml #{ current_path }/config/database.yml"
    end
  end
  
  desc "Run after setup"
  task :after_setup do    
    invoke 'deploy_custom:create_configuration_folder'
    invoke 'deploy_custom:upload_database_configuration'
  end
  
  desc "Create configuration folder"
  task :create_configuration_folder do
    on roles(:web) do
      execute "mkdir #{ deploy_to }/shared/config"
    end      
  end
    
  desc "Upload live database configuration file"
  task :upload_database_configuration do
    on roles(:web) do
      upload!(File.expand_path('config/live_database.yml'), "#{ deploy_to }/shared/config/database.yml")
    end    
  end
  
end