app.directive 'insertInput',[ '$compile', '$timeout', ($compile, $timeout) ->
  
    restrict: 'A'
    
    scope:
      content: '='
      linkInputTo: '='
      focusWhen: '='
    
    link: (scope, element, attrs) ->          
      
      scope.$watch 'content', ->      
        
        if(scope.content?)
          
          element.html scope.content.replace('{...}', "<input ng-model='linkInputTo' class='answer_input' x-stop-propagating-of-back-and-forward-keys-keyup-event />")
          
          $compile(element.contents()) scope
      
      scope.$watch 'focusWhen', ->
        
        $timeout ->
        
          element.find('.answer_input').focus()
          
                
]