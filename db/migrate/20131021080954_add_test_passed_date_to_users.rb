class AddTestPassedDateToUsers < ActiveRecord::Migration
  def change
    add_column :users, :test_passed_date, :date
  end
end
