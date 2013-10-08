class CreatePoints < ActiveRecord::Migration
  def change
    create_table :points do |t|
      t.integer :list_id
      t.integer :lesson_id
      t.boolean :is_standard, :default => true
      t.string :content
      t.integer :category_id
      t.string :point_type
      t.string :meaning_in_english
      t.string :meaning
      t.integer :sound_id           
    end
  end
end
