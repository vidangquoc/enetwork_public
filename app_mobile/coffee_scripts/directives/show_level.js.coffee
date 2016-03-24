app.directive 'showLevel', [ ->
    
  restrict: 'E'
  templateUrl: 'templates/show_level.html'
  replace: true
  scope:
    data: '='
  
  link: (scope, element, attrs) ->
    
    scope.$watch 'data', (-> update_level()), true
    
    update_level = ->
      
      if scope.data?
        
        scope.current_level = scope.data.around_levels[1]
      
]