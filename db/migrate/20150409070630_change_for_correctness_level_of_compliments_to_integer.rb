class ChangeForCorrectnessLevelOfComplimentsToInteger < ActiveRecord::Migration
  def change
    change_column :compliments, :for_correctness_level,  :integer
  end
end
