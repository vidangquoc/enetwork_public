class AddPronounciationToPoints < ActiveRecord::Migration
  def change
    add_column :points, :pronounciation, :string
  end
end
