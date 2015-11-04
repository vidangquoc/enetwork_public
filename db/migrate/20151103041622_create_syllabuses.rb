class CreateSyllabuses < ActiveRecord::Migration
  def change
    create_table :syllabuses do |t|
      t.string :name
      t.integer :syllabus_order

      t.timestamps
    end
  end
end
