class CreateJavascriptErrors < ActiveRecord::Migration
  def change
    create_table :javascript_errors do |t|
      t.string :message
      t.string :page_url
      t.string :script_url
      t.string :line_number
      t.datetime :created_at
    end
  end
end
