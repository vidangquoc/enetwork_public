app.directive 'insertBlank',[ '$compile', '$timeout', ($compile, $timeout) ->
  
    restrict: 'A'
    
    scope:
      content: '='
      
    link: (scope, element, attrs) ->          
      
      scope.$watch 'content', ->      
        
        if(scope.content?)
          
          blank = "<span class='question_blank' style='display: inline-block; width: 3em; border-bottom: solid gray 2px'></span>";
          
          element.html scope.content.replace('{...}', blank)
          
          $compile(element.contents()) scope
]