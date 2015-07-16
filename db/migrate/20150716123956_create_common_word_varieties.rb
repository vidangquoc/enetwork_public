class CreateCommonWordVarieties < ActiveRecord::Migration
  def change
    create_table :common_word_varieties do |t|
      t.integer :common_word_id
      t.string :content
      t.string :word_type
      t.string :meaning
      t.boolean :selected

      t.timestamps
    end
  end
end
