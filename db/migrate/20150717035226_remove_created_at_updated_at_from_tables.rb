class RemoveCreatedAtUpdatedAtFromTables < ActiveRecord::Migration
  def change
    remove_column :common_words, :created_at, :datetime
    remove_column :common_words, :updated_at, :datetime
    remove_column :grammar_points, :created_at, :datetime
    remove_column :grammar_points, :updated_at, :datetime
    remove_column :word_variations, :created_at, :datetime
    remove_column :word_variations, :updated_at, :datetime
  end
end
