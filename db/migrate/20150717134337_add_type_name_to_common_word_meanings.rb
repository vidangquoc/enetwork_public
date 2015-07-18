class AddTypeNameToCommonWordMeanings < ActiveRecord::Migration
  def change
    add_column :common_word_meanings, :type_name, :string
  end
end
