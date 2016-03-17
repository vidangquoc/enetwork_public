app.directive 'shakable',[ '$animate', '$timeout', ($animate, $timeout) ->
  
    restrict: 'A'
    
    scope:
      shake: '='
    
    link: (scope, element, attrs) ->
      
      console.log 'linked'
      
      scope.$watch 'shake', (value) ->
        
        if value
          
          $animate.addClass(element, 'on')
          
          $timeout ->
            
            $animate.removeClass(element, 'on')
            scope.shake = false
            
          , 700

]