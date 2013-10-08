set :application, "set your application name hereenetwork"

default_run_options[:pty] = true

set :repository,  "git@bitbucket.org:vidaica/enetwork_public.git"

# set :scm, :git # You can set :scm explicitly or Capistrano will make an intelligent guess based on known version control directory names
# Or: `accurev`, `bzr`, `cvs`, `darcs`, `git`, `mercurial`, `perforce`, `subversion` or `none`
set :scm, :git

set :deploy_to, "/home/vidaica/workspace/deployed_projects/enetwork_public"

#role :web, "your web-server here"                          # Your HTTP server, Apache/etc
#role :app, "your app-server here"                          # This may be the same as your `Web` server
#role :db,  "your primary db-server here", :primary => true # This is where Rails migrations will run
#role :db,  "your slave db-server here"

role :app, "localhost"
role :web, "localhost"
role :db, "localhost", :primary => true

#server "localhost", :app, :web, :db, :primary => true
#set :user, “foo”. If you log into your server with a different user name than you are logged into your local machine with
#set :scm_username, “foo”. If you access your source repository with a different user name than you are logged into your local machine with
set :use_sudo, false

#cap -h => asking Capistrano what it knows about itself.
#cap -H => like cap -h, but give you a verbose description of what each option does
#cap -T => ask Capistrano what “tasks” it is aware of.
#cap -e deploy:web:disable => get more in-depth help on any of tasks
#cap deploy:check => check if all the dependencies are in place. 

#cap deploy:setup => set up the basic directory tree


# if you want to clean up old releases on each deploy uncomment this:
# after "deploy:restart", "deploy:cleanup"

# if you're still using the script/reaper helper you will need
# these http://github.com/rails/irs_process_scripts

# If you are using Passenger mod_rails uncomment this:
# namespace :deploy do
#   task :start do ; end
#   task :stop do ; end
#   task :restart, :roles => :app, :except => { :no_release => true } do
#     run "#{try_sudo} touch #{File.join(current_path,'tmp','restart.txt')}"
#   end
# end