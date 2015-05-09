class AddPossiblePronunciationsToPoints < ActiveRecord::Migration
  def change
    add_column :points, :possible_pronunciations, :string
  end
end
