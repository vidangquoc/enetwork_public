app.directive 'newLevelModal', [ '$ionicModal', ($ionicModal)->
  
  restrict: 'E'
  scope:
    visible: '='
    new_level: '=newLevel'
    
  link: (scope, element, attrs) ->
    
    $ionicModal.fromTemplateUrl('templates/new_level_modal.html',
      scope: scope
      animation: 'slide-in-up'
    )
    .then (modal) ->
      
      scope.$on '$destroy',      -> modal.remove()
      scope.$on 'modal.hidden',  -> scope.visible = false
      scope.$on 'modal.removed', -> scope.visible = false
  
      scope.$watch 'visible', (value) ->
        
        return if !value? #do nothing if value is undefined
                
        modal[if value then 'show' else 'hide']()
      
      scope.hide_modal = -> modal.hide()
        
]      