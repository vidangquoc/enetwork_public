class AddFetchedToSound < ActiveRecord::Migration
  def change
    add_column :sounds, :fetched, :boolean, :default => false
  end
end
