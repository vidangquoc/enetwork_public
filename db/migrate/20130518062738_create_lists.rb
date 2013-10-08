class CreateLists < ActiveRecord::Migration
  def change
    create_table :lists do |t|
      t.string :name
      t.boolean :is_standard
      t.integer :list_order
      
      t.timestamps
    end
  end
end
