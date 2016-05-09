class CreateReviews < ActiveRecord::Migration
  def change
    create_table :reviews do |t|
      t.integer :user_id
      t.integer :point_id
      t.integer :current_skill, limit: 1
      t.boolean :is_active, default: true
    end
  end
end
