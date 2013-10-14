class RemoveLevelIdFromTakenTests < ActiveRecord::Migration
  def change
    remove_column :taken_tests, :level_id
  end
end
