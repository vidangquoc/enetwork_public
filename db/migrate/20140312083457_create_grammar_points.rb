class CreateGrammarPoints < ActiveRecord::Migration
  def change
    create_table :grammar_points do |t|
      t.integer :lesson_id
      t.string :content

      t.timestamps
    end
  end
end
