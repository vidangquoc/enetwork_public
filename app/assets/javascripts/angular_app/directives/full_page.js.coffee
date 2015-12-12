app.directive 'fullPage', [ '$timeout', ($timeout)->
  
    restrict: 'A', # only activate on element attribute
    
    link: (scope, element) ->
      
      resize_to_full = ->
        
        console.log 'resized'
        
        top_navbar = $('#top_navbar').height()
    
        bottom_navbar = $('#bottom_navbar').height()
      
        body = $('body').height()
      
        element.css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
      
      $timeout resize_to_full, 200
        
      $(window).on 'resize.enetwork load.enetwork', resize_to_full
      
      scope.$on "$destroy", -> $(window).off('resize.enetwork load.enetwork')
]