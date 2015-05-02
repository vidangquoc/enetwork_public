class AddGoogleSearchKeyToPoints < ActiveRecord::Migration
  def change
    add_column :points, :google_search_key, :string, default: nil
  end
end
