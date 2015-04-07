class AddImageOfBelovedReadyToUsers < ActiveRecord::Migration
  def change
    add_column :users, :image_of_beloved_ready, :boolean, default: false
  end
end
