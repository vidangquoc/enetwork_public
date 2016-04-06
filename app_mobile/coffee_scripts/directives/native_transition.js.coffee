app.directive 'nativeTransition', ['$ionicGesture', '$ionicPlatform', ($ionicGesture, $ionicPlatform) ->
    {
      restrict: 'A'
      link: (scope, element, attrs) ->
        
        $ionicGesture.on 'tap', ((e) ->
          direction = attrs.direction
          transitiontype = attrs.transitiontype
          switch transitiontype
            when 'slide'
              window.plugins.nativepagetransitions.slide { 'direction': direction }, ((msg) ->
              ), (msg) ->
                serverLogger.log('transition error: ' + msg) 
            when 'flip'
              window.plugins.nativepagetransitions.flip { 'direction': direction }, ((msg) ->
              ), (msg) -> 
                serverLogger.log('transition error: ' + msg) 
            when 'fade'
              window.plugins.nativepagetransitions.fade {}, ((msg) ->
              ), (msg) ->
                serverLogger.log('transition error: ' + msg) 
            when 'drawer'
              window.plugins.nativepagetransitions.drawer {
                'origin': direction
                'action': 'open'
              }, ((msg) ->
              ), (msg) ->
                serverLogger.log('transition error: ' + msg) 
            when 'curl'
              window.plugins.nativepagetransitions.curl { 'direction': direction }, ((msg) ->
              ), (msg) ->
                serverLogger.log('transition error: ' + msg) 
            else
              window.plugins.nativepagetransitions.slide { 'direction': direction }, ((msg) ->
              ), (msg) ->
                serverLogger.log('transition error: ' + msg) 
        ), element
    }
]