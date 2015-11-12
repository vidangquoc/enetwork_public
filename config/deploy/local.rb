set :deploy_to, "/home/vidaica/personal/deployed_projects/enetwork_public"
set :repo_url,  "file:///home/vidaica/personal/deployed_projects/repositories/enetwork_public"
set :stage, :local
set :branch, 'production'
set :ssh_options, { user: 'vidaica' }

role :app, 'localhost'
role :web, 'localhost'
role :db, 'localhost'
role :worker, 'localhost'
