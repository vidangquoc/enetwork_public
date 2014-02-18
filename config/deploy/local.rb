set :deploy_to, "/home/vidaica/workspace/deployed_projects/enetwork_public"
set :repo_url,  "file:///home/vidaica/workspace/deployed_projects/repositories/enetwork_public"
set :stage, :local
set :branch, 'master'

role :app, 'localhost'
role :web, 'localhost'
role :db, 'localhost'
role :worker, 'localhost'
