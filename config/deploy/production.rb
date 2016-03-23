set :deploy_to, "/home/deployer/www/enetwork_public"
set :repo_url,  'git@bitbucket.org:vidaica/enetwork_public.git'
set :stage, :production
set :branch, 'master'
set :ssh_options, { user: 'deployer' }

role :app, 'digitalocean'
role :web, 'digitalocean'
role :db, 'digitalocean'
role :worker, 'digitalocean'