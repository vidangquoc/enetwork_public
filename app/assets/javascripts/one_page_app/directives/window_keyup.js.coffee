app.directive 'windowKeyup', [ ->
  
    restrict: 'E', # only activate on element
    
    scope:
      arrow_up: '&'
    
    link: (scope, element, attrs) ->
      
      $(window).on 'keyup.enetwork', (event) ->

        scope.arrow_up() if event.which == 38 && attrs.arrowUp
        
        scope.$parent.$eval(attrs.arrowRight) if event.which == 39 && attrs.arrowRight?
          
        scope.$parent.$eval(attrs.enter) if event.which == 13 && attrs.enter?
      
      scope.$on "$destroy", -> $(window).off('keyup.enetwork')
]