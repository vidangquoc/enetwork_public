class RemoveCategoryIdFromPoints < ActiveRecord::Migration
  def change
    remove_column :points, :category_id
  end
end
