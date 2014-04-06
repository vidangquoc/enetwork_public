# config valid only for Capistrano 3.1
lock '3.1.0'

set :application, 'enetwork'
set :rails_env, 'production'
set :ssh_options, { user: 'deployer' }

set :delayed_job_server_role, :worker
set :delayed_job_args, "-n 2"

#after 'deploy:publishing', 'delayed_job:restart'
after 'deploy:publishing', 'deploy:restart'                                     
namespace :deploy do                                                            
  task :restart do                                                                                                               
    invoke 'delayed_job:restart'                                                
  end                                                                           
end
after "deploy:restart", "deploy:cleanup"

# Default branch is :master
# ask :branch, proc { `git rev-parse --abbrev-ref HEAD`.chomp }

# Default deploy_to directory is /var/www/my_app
# set :deploy_to, '/var/www/my_app'

# Default value for :scm is :git
# set :scm, :git

# Default value for :format is :pretty
# set :format, :pretty

# Default value for :log_level is :debug
# set :log_level, :debug

# Default value for :pty is false
# set :pty, true

# Default value for :linked_files is []
set :linked_files, %w{config/database.yml config/constants.yml config/app_config.rb}

# Default value for linked_dirs is []
set :linked_dirs, %w{log tmp/pids tmp/cache tmp/sockets vendor/bundle public/system tmp/backup}

# Default value for default_env is {}
#set :default_env, { path: "/opt/ruby/bin:$PATH" }

# Default value for keep_releases is 5
# set :keep_releases, 5


