class CreateMetrics < ActiveRecord::Migration
  def change
    create_table :metrics, :id => false do |t|
      t.integer :group_id, limit: 8
      t.datetime :start_time
      t.datetime :end_time
      t.string :created_at
    end
  end
end
