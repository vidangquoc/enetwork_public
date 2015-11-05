class RemoveNumberFromLevels < ActiveRecord::Migration
  def change
    remove_column :levels, :number
  end
end
