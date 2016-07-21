Lesson.all.each do |lesson|
  content = Nokogiri::HTML.fragment(lesson.content)
  content.css("span.translator").each do |node|
    if !node['title'].blank?
      node['x-title'] = node['title']
      node.delete('title')
    end
  end
  lesson.update_attribute :content, content.to_html
end.count