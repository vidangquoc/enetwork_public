set :deploy_to, "/home/vidaica/www/enetwork_public"
set :repo_url,  'git@bitbucket.org:vidaica/enetwork_public.git'
set :stage, :production
set :branch, 'production'


role :app, '162.243.95.229'
role :web, '162.243.95.229'
role :db, '162.243.95.229'
role :worker, '162.243.95.229'