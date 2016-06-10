namespace :cleaner do
  
  desc 'Clear application log table'
  task :clear_app_logs do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do          
          execute :rake, "db:clear_app_logs"
        end
      end
    end
  end
  
  desc 'Delete failed delayed jobs'
  task :clear_failed_jobs do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do          
          execute :rake, "db:clear_failed_jobs"
        end
      end
    end
  end
  
  desc 'Clear cache files'
  task :clear_cache do
    on roles(:app) do
      within release_path do
        with rails_env: fetch(:rails_env) do          
          execute :rake, "cache:clear"
        end
      end
    end
  end

end