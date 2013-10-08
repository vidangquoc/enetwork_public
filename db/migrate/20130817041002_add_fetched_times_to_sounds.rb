class AddFetchedTimesToSounds < ActiveRecord::Migration
  def change
    add_column :sounds, :fetched_times, :integer, :default => 0
  end
end
