class AddIndexToPointsContent < ActiveRecord::Migration
  def change
    add_index :points, :content
  end
end
