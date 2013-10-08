class CreateUserPoints < ActiveRecord::Migration
  def change
    create_table :user_points do |t|
      t.integer :user_id, :default => 0
      t.integer :point_id, :default => 0
      t.integer :reviewed_times, :default => 0
      t.integer :effectively_reviewed_times, :default => 0
      t.date :review_due_date
      t.date :last_reviewed_date
    end
  end
end
