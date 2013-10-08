class CreateTakenTestItems < ActiveRecord::Migration
  def change
    create_table :taken_test_items do |t|
      t.integer :taken_test_id
      t.integer :question_id
      t.integer :chosen_answer_id     
    end
  end
end
