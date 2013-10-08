class AddLevelIdToTakenTests < ActiveRecord::Migration
  def change
    add_column :taken_tests, :level_id, :integer
  end
end
