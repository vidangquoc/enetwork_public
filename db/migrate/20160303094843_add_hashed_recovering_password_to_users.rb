class AddHashedRecoveringPasswordToUsers < ActiveRecord::Migration
  def change
    add_column :users, :hashed_recovering_password, :string
  end
end
