class AddMeaningFindingTimesToCommonWords < ActiveRecord::Migration
  def change
    add_column :common_words, :meaning_finding_times, :integer, default: 0
    add_column :common_words, :meaning_fetched, :boolean, default: false
  end
end
