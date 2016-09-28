for directive in ['button', 'btn', 'i', 'a']
  
  app.directive directive,[ '$state', ($state) ->
    
    restrict: 'EC'
  
    link: (scope, element, attrs) ->
      
      if !attrs.trackAction? && !attrs.noTrackAction?
        
        tracked_parent = element.closest('[x-track-action], [x-no-track-action]')
        
        if tracked_parent.length == 0
          
          console.log "Potential untracked action: " + jQuery?('<div>').append(element.clone()).html()
          
          element.css({border: 'solid red 5px', lineHeight: '2em'})
          
  ]