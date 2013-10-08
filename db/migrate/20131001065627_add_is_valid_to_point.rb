class AddIsValidToPoint < ActiveRecord::Migration
  def change
    add_column :points, :is_valid, :boolean, :default => false
  end
end
