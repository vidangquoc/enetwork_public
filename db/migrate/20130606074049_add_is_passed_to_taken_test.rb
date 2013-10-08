class AddIsPassedToTakenTest < ActiveRecord::Migration
  def change
    add_column :taken_tests, :is_passed, :boolean
  end
end
