class CopyArticlesToLessons < ActiveRecord::Migration
  def change
    Article.all.each do |article|
      lesson = Lesson.new
      lesson.content = article.content
      lesson.article_id = article.id
      lesson.name = article.title
      lesson.syllabus_id = -1
      lesson.save
    end
  end
end
