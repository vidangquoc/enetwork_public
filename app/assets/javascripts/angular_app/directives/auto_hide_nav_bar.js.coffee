app.directive 'autoHideNavBar', [ ->
  
    restrict: 'A'
    
    scope:
      
      visible: '=navBarVisible'
    
    link: (scope, element) ->
      
      element.autoHidingNavbar(disableAutohide: true)
    
      scope.$on '$destroy', -> element.autoHidingNavbar('destroy')
      
      scope.$watch 'visible', (value) ->

        if value == true
          
          element.autoHidingNavbar('show')
          
          $('#main_container').css(paddingTop: '50px')
          
        else
          
          element.autoHidingNavbar('hide')
          
          $('#main_container').css(paddingTop: '0px')
          
        $(window).trigger('resize')
]