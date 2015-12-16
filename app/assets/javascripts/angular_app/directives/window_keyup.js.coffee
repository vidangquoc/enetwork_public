app.directive 'windowKeyup', ['$timeout', ($timeout)->
    restrict: 'E'
    replace: true
    scope:
      up_arrow: '&upArrow'
      right_arrow: '&rightArrow'
      enter: '&'
      enabled: '='
    link: (scope, element, attrs) ->
      
      timeout_id = null
      
      $(window).off('keyup.enetwork').on 'keyup.enetwork', (event) ->
        
        $timeout.cancel(timeout_id) if timeout_id?
        
        #put the execution in a timeout to handle a bug of the event gets fired twice in some circumstances
        timeout_id = $timeout ->
          
          if scope.enabled
          
            if event.which == 38 && attrs.upArrow
              
              scope.$apply(scope.up_arrow)
            
            if event.which == 39 && attrs.rightArrow?
              
              scope.$apply(scope.right_arrow)
              
            if event.which == 13 && attrs.enter?
              
              scope.$apply(scope.enter)
        
        , 100
        
      scope.$on "$destroy", -> $(window).off('keyup.enetwork')

]