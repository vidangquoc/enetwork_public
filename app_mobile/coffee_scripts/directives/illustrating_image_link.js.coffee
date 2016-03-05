app.directive 'illustratingImageLink',[ ->
  
    restrict: 'A'
    
    link: (scope, element, attrs) ->
      
      element.on('click', ->
        window.open("https://www.google.com/search?safe=active&tbm=isch&q=" + attrs.searchKey, '_self')
      )

]