app.directive 'shake',[ '$animate', '$timeout', ($animate, $timeout) ->
  
    restrict: 'A'
    
    scope:
      shake: '='
    
    link: (scope, element, attrs) ->
      
      scope.$watch 'shake', (value) ->
        
        if value
          
          $animate.addClass(element, 'animated shake')
          
          $timeout ->
            
            $animate.removeClass(element, 'animated shake')
            scope.shake = false
            
          , 1000

]