class AddSplitContentToPoints < ActiveRecord::Migration
  def change
    add_column :points, :split_content, :string
  end
end
