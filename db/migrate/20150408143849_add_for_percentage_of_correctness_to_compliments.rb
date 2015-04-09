class AddForPercentageOfCorrectnessToCompliments < ActiveRecord::Migration
  def change
    add_column :compliments, :for_percentage_of_correctness, :integer
  end
end
