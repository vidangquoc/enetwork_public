namespace :daemons do

  def daemons_roles
    fetch(:delayed_job_server_role, :app)
  end

  desc 'Stop the delayed_job process'
  task :stop do
    on roles(daemons_roles) do
      within release_path do    
        with rails_env: fetch(:rails_env) do
          execute :rake, 'daemons:stop'
        end
      end
    end
  end

  desc 'Start the delayed_job process'
  task :start do
    on roles(daemons_roles) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, 'daemons:start'
        end
      end
    end
  end

  desc 'Restart the delayed_job process'
  task :restart do
    on roles(daemons_roles) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rake, 'daemons:stop'
          execute :rake, 'daemons:start'
        end
      end
    end
  end

end