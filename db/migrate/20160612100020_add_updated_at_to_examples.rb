class AddUpdatedAtToExamples < ActiveRecord::Migration
  def change
    add_column :examples, :updated_at, :datetime
  end
end
