class AddDeletedAtToExamples < ActiveRecord::Migration
  def change
    add_column :examples, :deleted_at, :datetime
    add_index :examples, :deleted_at
  end
end
