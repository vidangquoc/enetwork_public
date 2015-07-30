class AddPopularityToCommonWordMeanings < ActiveRecord::Migration
  def change
    add_column :common_word_meanings, :popularity, :integer, default: 1
  end
end
