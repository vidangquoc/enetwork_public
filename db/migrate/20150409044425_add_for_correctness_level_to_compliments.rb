class AddForCorrectnessLevelToCompliments < ActiveRecord::Migration
  def change
    add_column :compliments, :for_correctness_level, :string
    remove_column :compliments, :for_percentage_of_correctness
  end
end
