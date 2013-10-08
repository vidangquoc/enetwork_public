class AddMainExampleIdToPoints < ActiveRecord::Migration
  def change
    add_column :points, :main_example_id, :integer
  end
end