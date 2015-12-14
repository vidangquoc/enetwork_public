app.directive 'windowKeyup', ->
    restrict: 'E'
    replace: true
    scope:
      up_arrow: '&upArrow'
      right_arrow: '&rightArrow'
      enter: '&'
      enabled: '='
    link: (scope, element, attrs) ->
      
      $(window).off('keyup.enetwork').on 'keyup.enetwork', (event) ->
        
        if scope.enabled
        
          if event.which == 38 && attrs.upArrow
            
            scope.$apply(scope.up_arrow)
          
          if event.which == 39 && attrs.rightArrow?
            
            scope.$apply(scope.right_arrow)
            
          if event.which == 13 && attrs.enter?
            
            scope.$apply(scope.enter)
      
      scope.$on "$destroy", -> $(window).off('keyup.enetwork')
