class ChangeArticleLinksInLessons < ActiveRecord::Migration
  def change
    Lesson.all.each do |lesson|
      content = Nokogiri::HTML.fragment(lesson.content)
      content.css("a").each do |node|
        node['href'] = '#' + node['href'] if node['href'] =~ /^\/articles\//
      end
      lesson.update_attribute :content, content.to_html
    end
  end
end
