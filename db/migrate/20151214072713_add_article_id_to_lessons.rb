class AddArticleIdToLessons < ActiveRecord::Migration
  def change
    add_column :lessons, :article_id, :integer
  end
end
