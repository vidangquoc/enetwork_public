app.directive 'insertInput',[ '$compile', ($compile) ->
  
    restrict: 'A'
    
    scope:
      content: '='
      linkInputTo: '='
    
    link: (scope, element, attrs) ->          
      
      scope.$watch 'content', ->
        
        if(scope.content?)
          
          element.html scope.content.replace('{...}', "<input ng-model='linkInputTo' class='answer_input' />")
          
          $compile(element.contents()) scope
      
          #scope.input = scope.linkInputTo || ""
          
      #scope.$watch 'input', ->
        
      #  scope.linkInputTo = scope.input

]