app.directive 'fullPage', [ '$timeout', ($timeout)->
  
    restrict: 'A', # only activate on element attribute
    
    link: (scope, element) ->
      
      resize_to_full = ->
        
        #top_navbar = $('#top_navbar').height()
        
        top_navbar = parseInt( $('#main_container').css('padding-top'), 10 )
    
        bottom_navbar = $('#bottom_navbar').height()
      
        body = $('body').height()
      
        element.css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
      
      scope.$on "$routeChangeSuccess", -> $timeout(resize_to_full, 500)
      
      $(window).on 'resize.enetwork load.enetwork', ->
        
        resize_to_full()
        
      scope.$on "$destroy", -> $(window).off('resize.enetwork load.enetwork')
      
]