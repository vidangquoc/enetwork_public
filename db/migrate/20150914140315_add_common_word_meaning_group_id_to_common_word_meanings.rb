class AddCommonWordMeaningGroupIdToCommonWordMeanings < ActiveRecord::Migration
  def change
    add_column :common_word_meanings, :common_word_meaning_group_id, :integer
  end
end