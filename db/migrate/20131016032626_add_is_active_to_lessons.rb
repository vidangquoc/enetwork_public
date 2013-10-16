class AddIsActiveToLessons < ActiveRecord::Migration
  def change
    add_column :lessons, :active, :boolean, :default => false
  end
end
