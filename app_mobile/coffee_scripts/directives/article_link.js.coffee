app.directive 'articleLink',[ ->
  
    restrict: 'A'
    
    link: (scope, element, attrs) ->
      
      element.attr('href', '#/lessons/' + attrs.articleId)

]