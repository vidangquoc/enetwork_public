class ChangeDelayedJobsHandlerFromTextToMediumText < ActiveRecord::Migration
  def change
    change_column :delayed_jobs, :handler, :text, limit: 16.megabytes - 1
  end
end
