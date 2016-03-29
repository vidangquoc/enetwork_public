class CreateSlowQueries < ActiveRecord::Migration
  def change
    create_table :slow_queries do |t|
      t.float :duration
      t.text :query
      t.datetime :created_at
    end
  end
end
