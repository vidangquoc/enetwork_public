app.directive 'stopPropagatingOfBackAndForwardKeysKeyupEvent', [ ->
  
    restrict: 'A'
    
    link: (scope, element) ->
      
      console.log "LINKED"
      
      element.on "keyup", (event) ->
        
        console.log "key up"
        
        console.log event.keyCode
        
        if event.keyCode == 37 || event.keyCode == 39 #back and forward keys
          
          console.log "stop"
          
          event.preventDefault()
          
          event.stopPropagation()
      
      scope.$on "$destroy", -> element.off "keyup"
      
]