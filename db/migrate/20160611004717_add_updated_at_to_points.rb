class AddUpdatedAtToPoints < ActiveRecord::Migration
  def change
    add_column :points, :updated_at, :datetime
  end
end
