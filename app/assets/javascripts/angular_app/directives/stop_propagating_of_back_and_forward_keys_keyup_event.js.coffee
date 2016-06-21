app.directive 'stopPropagatingOfBackAndForwardKeysKeyupEvent', [ ->
  
    restrict: 'A'
    
    link: (scope, element) ->
      
      element.on "keyup", (event) ->
        
        if event.keyCode == 37 || event.keyCode == 39 #back and forward keys
          
          event.preventDefault()
          
          event.stopPropagation()
      
      scope.$on "$destroy", -> element.off "keyup"
      
]