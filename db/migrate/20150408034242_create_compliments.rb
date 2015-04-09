class CreateCompliments < ActiveRecord::Migration
  def change
    create_table :compliments do |t|
      t.string :from
      t.string :for_task
      t.string :for_gender
      t.string :content
    end
  end
end
