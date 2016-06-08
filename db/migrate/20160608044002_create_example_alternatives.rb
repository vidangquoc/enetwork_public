class CreateExampleAlternatives < ActiveRecord::Migration
  def change
    create_table :example_alternatives do |t|
      t.integer :example_id
      t.string :content

      t.timestamps
    end
  end
end
