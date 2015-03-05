class CreateWordVariations < ActiveRecord::Migration
  def change
    create_table :word_variations do |t|
      t.integer :point_id
      t.string :content

      t.timestamps
    end
  end
end
