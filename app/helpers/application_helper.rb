module ApplicationHelper  
  
  def include_javascript(file)
    content_for :extra_javascripts do
      javascript_include_tag file
    end     
  end
  
  def include_stylesheet(file)
    content_for :extra_stylesheets do
      stylesheet_link_tag file
    end     
  end
   
  def wrap_message_with_tag(message, tag, tag_id)
    "<#{tag} id='#{tag_id}' >#{message}</#{tag}>".html_safe
  end
  
  def alert_error(error)
    "<span id='#{error.on_attribute}_#{error.type}_error' >#{error.message}</span>".html_safe
  end
  
  #def point_categories
  #  [
  #    Point::CATEGORIES[:word][:value]        => t('point.category.word'),
  #    Point::CATEGORIES[:expression][:value]  => t('point.category.expression'),
  #    Point::CATEGORIES[:grammar][:value]     => t('point.category.grammar'),
  #    Point::CATEGORIES[:idiom][:value]       => t('point.category.idiom')
  #  ]
  #end
  
  def yield_or(name, content = nil, &block)
    if content_for?(name)
      content_for(name)
    else
      block_given? ? capture(&block) : content
     end
  end
  
  def readable_domain_name
    %w{hoc thuoc long tieng anh.com}.map do |word|
      "<span style='margin-left:2px'>#{word}</span>"
    end
    .join('').html_safe
  end
  
  def tooltipize_lesson_content(content)
    
    tooltipized_content = content
    
    open_index = close_index = 0
    
    while open_index and close_index
      open_index = tooltipized_content.index('[[')
      close_index = tooltipized_content.index(']]')
      if open_index and close_index
        tooltip_title = ActionView::Base.full_sanitizer.sanitize(tooltipized_content[open_index + 2, close_index - open_index- 2])
        tooltip = "<a class='btn btn-xs btn-info vi-tip' data-toggle='tooltip' data-placement='top' data-trigger='click hover' title='#{tooltip_title}'>vi</a>"
        tooltipized_content[open_index, close_index - open_index + 2] = tooltip
      end
    end
    
    tooltipized_content
    
  end
  
  def markup_for_grammar_points_in_lesson_content(content)
    
    markupized_content = content
    
    open_index = close_index = 0
    
    while open_index and close_index
      open_index = markupized_content.index('{gp:')
      close_index = markupized_content.index('}')
      if open_index and close_index
        grammar_point_content = markupized_content[open_index + 4, close_index - open_index- 4].strip
        grammer_point_id = if grammar_point_content =~ /^\d+/
          grammar_point_content.match(/^\d+/)[0]       
        end
        grammar_point_content = grammar_point_content.sub(/^\d+/, '').strip
        grammar_point_content = "<div id = 'grammar_point_#{grammer_point_id}'>#{grammar_point_content}</div>"
        markupized_content[open_index, close_index - open_index + 1] = grammar_point_content
      end
    end
    
    markupized_content
    
  end
  
end
