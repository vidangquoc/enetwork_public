app.directive 'translator', ->
  
  restrict: 'C'
  
  replace: true
  
  link: (scope, element, attrs) ->
    
    element.append $('<div>').addClass('mark').html('vi')
    
    $tooltip_trigger = $('<div>').addClass('tooltip-trigger').attr('title', attrs.title).html('vi')
    
    element.append $tooltip_trigger
    
    #element.attr('title', '')
    
    $tooltip_trigger.powerTip placement: 'nw-alt', fadeInTime: 0, offset: 8, smartPlacement: true