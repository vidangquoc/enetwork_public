class ChangePossiblePronunciationsToText < ActiveRecord::Migration
  def change
    change_column :points, :possible_pronunciations, :text
  end
end
