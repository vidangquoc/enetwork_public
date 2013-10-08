class CreateAdministrators < ActiveRecord::Migration
  def change
    create_table :administrators do |t|
      t.string :email
      t.string :hashed_password
      t.string :salt
      t.string :role

      t.timestamps
    end
  end
end
