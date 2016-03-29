class CreateSlowRequests < ActiveRecord::Migration
  def change
    create_table :slow_requests do |t|
      t.string :controller
      t.string :action
      t.float :duration
      t.float :db_runtime
      t.float :view_runtime
      t.text :params
      t.datetime :created_at
    end
  end
end
