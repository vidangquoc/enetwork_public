class AddIsValidToQuestion < ActiveRecord::Migration
  def change
    add_column :questions, :is_valid, :boolean, :default => false
  end
end
