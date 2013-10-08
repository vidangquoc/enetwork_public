module ApplicationHelper  
  #def error_on(model, attribute, id_prefix = nil)
    #render(:partial =>'shared/error_message', :locals => {:model =>model, :attribute => attribute, :id_prefix => id_prefix })
  #end
  def include_javascript(file)
    render :partial => 'shared/include_javascript', :locals => {:file => file}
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
  
end
