class AddIsSupportingToPoints < ActiveRecord::Migration
  def change
    add_column :points, :is_supporting, :boolean, default: false
  end
end