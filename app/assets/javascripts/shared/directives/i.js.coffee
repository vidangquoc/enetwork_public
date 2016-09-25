for directive in ['button', 'btn', 'i', 'a']
  
  app.directive directive,[ ->
    
    restrict: 'EC'
  
    link: (scope, element, attrs) ->
      
      if !attrs.trackAction? && !attrs.noTrackAction?
        
        console.log "Potential untracked action: " + jQuery?('<div>').append(element.clone()).html()
        
        element.css({border: 'solid red 5px', lineHeight: '2em'})
      
  
  ]