Lesson.all.each do |lesson|
  content = Nokogiri::HTML.fragment(lesson.content)
  content.css("a").each do |node|
    #node['href'] = '#' + node['href'] if node['href'] =~ /^\/articles\//
    if node['href'] =~ /^#\/articles\//
      article_id = node['href'].match(/\d+$/)[0].to_i
      lesson_id = Lesson.find_by(article_id: article_id).id
      node['href'] = "#/articles/#{lesson_id}"
    end
  end
  lesson.update_attribute :content, content.to_html
end
