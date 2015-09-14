class CreateCommonWordMeaningGroups < ActiveRecord::Migration
  def change
    create_table :common_word_meaning_groups do |t|
      t.string :name
    end
  end
end
