set :deploy_to, "/home/deployer/www/enetwork_public"
set :repo_url,  'git@bitbucket.org:vidaica/enetwork_public.git'
set :stage, :production
set :branch, 'production'
set :ssh_options, { user: 'deployer' }

role :app, 'servermania'
role :web, 'servermania'
role :db, 'servermania'
role :worker, 'servermania'