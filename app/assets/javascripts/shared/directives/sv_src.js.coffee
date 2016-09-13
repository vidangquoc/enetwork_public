app.directive 'svSrc', [ 'Constants', '$timeout', (Constants, $timeout) ->
  
    restrict: 'A'
    scope:
      svSrc: '@'
    
    link: (scope, element, attrs) ->
      
      loadImage = ->
        
        if scope.svSrc? && scope.svSrc != ""
          
          img_src = Constants.asset_host + remove_slashes_at_the_beginning(scope.svSrc)
          
          console.log img_src
          
          element.hide()
          
          img = new Image()
          
          img.src = img_src
        
          img.onload = ->
            
            element.attr('src', img_src).show()
            
            img = null #dispose image object
      
      scope.$watch 'svSrc', ->
        
        loadImage()
        
      remove_slashes_at_the_beginning = (url)-> url.replace(/^(\s)*(\/)*/, '')
        
]