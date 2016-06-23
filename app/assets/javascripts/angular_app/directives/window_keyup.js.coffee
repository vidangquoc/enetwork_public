app.directive 'windowKeyup', [ '$timeout', ($timeout)->
    restrict: 'E'
    replace: true
    scope:
      up_arrow: '&upArrow'
      right_arrow: '&rightArrow'
      left_arrow: '&leftArrow'
      enter: '&'
      enabled: '='
    link: (scope, element, attrs) ->
      
      last_fired = null
      
      last_key_code = null
      
      $timeout ->
      
        $(window).off('keyup.enetwork').on 'keyup.enetwork', (event) ->
          
          now = time_in_milliseconds()
          
          if ( !last_fired? || (event.which != last_key_code) || (now - last_fired > 500) ) && scope.enabled
            
            fired = false
          
            if event.which == 38 && attrs.upArrow
              
              scope.$apply(scope.up_arrow)
              
              fired = true
            
            if event.which == 39 && attrs.rightArrow?
              
              scope.$apply(scope.right_arrow)
              
              fired = true
            
            if event.which == 37 && attrs.leftArrow?
              
              scope.$apply(scope.left_arrow)
              
              fired = true
              
            if event.which == 13 && attrs.enter?
              
              scope.$apply(scope.enter)
              
              fired = true
              
            if fired
              
              last_fired = time_in_milliseconds()
              
              last_key_code = event.which
      , 500    
        
      scope.$on "$destroy", -> $(window).off('keyup.enetwork')
      
      time_in_milliseconds = ->  (new Date()).getTime()

]