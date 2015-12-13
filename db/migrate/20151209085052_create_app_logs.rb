class CreateAppLogs < ActiveRecord::Migration
  def change
    create_table :app_logs do |t|
      t.string :log_type
      t.text :content
      t.datetime :created_at
    end
  end
end
