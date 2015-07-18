class ChangeMeaningOfCommonWordMeaningToText < ActiveRecord::Migration
  def change
    change_column :common_word_meanings, :meaning, :text
  end
end
