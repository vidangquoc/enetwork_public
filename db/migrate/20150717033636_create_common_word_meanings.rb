class CreateCommonWordMeanings < ActiveRecord::Migration
  def change
    create_table :common_word_meanings do |t|
      t.integer :common_word_id
      t.string :content
      t.string :word_type
      t.string :meaning
      t.boolean :selected, default: false
    end
  end
end
