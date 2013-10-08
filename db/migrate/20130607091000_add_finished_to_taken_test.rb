class AddFinishedToTakenTest < ActiveRecord::Migration
  def change
    add_column :taken_tests, :finished, :boolean, :default => false
  end
end
