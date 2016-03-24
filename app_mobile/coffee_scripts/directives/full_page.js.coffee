app.directive 'fullPage', [ '$timeout', ($timeout)->
  
    restrict: 'A', # only activate on element attribute
    
    link: (scope, element) ->
      
      resize_to_full = ->
        
        top_navbar = 44 #fixed height
    
        viewport_height = $(window).height()
        
        element.css( height: viewport_height - top_navbar).show()
      
      #scope.$on "$routeChangeSuccess", -> 
      #  $timeout(resize_to_full, 200)
      #  $timeout(resize_to_full, 800)
      #  $timeout(resize_to_full, 2000)
      
      $(window).on 'resize.enetwork load.enetwork', ->
        
        resize_to_full()
        
      scope.$on "$destroy", -> $(window).off('resize.enetwork load.enetwork')
      
      resize_to_full()
      
]