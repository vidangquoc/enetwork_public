class CreateExamples < ActiveRecord::Migration
  def change
    create_table :examples do |t|
      t.integer :point_id
      t.string :content
      t.string :meaning     
    end
  end
end
