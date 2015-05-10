class AddUpdatedAtToSounds < ActiveRecord::Migration
  def change
    add_column :sounds, :updated_at, :datetime
  end
end
