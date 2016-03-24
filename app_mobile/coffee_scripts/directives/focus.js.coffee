app.directive 'focus', ['$timeout', ($timeout) ->
  
    restrict: 'A'
    scope:
      focus: '='
    
    link: (scope, element, attrs) ->
      
      scope.$watch 'focus', ->
        
        $timeout ->
          element[0].focus()
        , 500
        
]