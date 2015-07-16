class CreateCommonWords < ActiveRecord::Migration
  def change
    create_table :common_words do |t|
      t.string :content
      t.string :word_type
      t.string :meaning
      t.text :context

      t.timestamps
    end
  end
end
