class AddImageOfBelovedToUsers < ActiveRecord::Migration
  def change
    add_column :users, :image_of_beloved, :string
    add_column :users, :relationship_to_beloved, :string
  end
end
