app.directive 'teaserUpdateModal', [ '$ionicModal', 'httpApi', '$timeout', ($ionicModal, httpApi, $timeout)->

  restrict: 'E'
  scope:
    visible: '='
    data: '='
    
  link: (scope, element, attrs) ->
    
    scope.teasers = []
      
    httpApi.get("friend_teasers").then((response)->
      
      scope.teasers = response.data
      
      $ionicModal.fromTemplateUrl('templates/teaser_update_modal.html',
        scope: scope
        animation: 'slide-in-up'
      )
      .then (modal) ->
        
        scope.$on '$destroy',      -> modal.remove()
        
        scope.$on 'modal.hidden',  ->
          
          if scope.visible
            
            scope.visible = false
            update_teaser()
            
        scope.$on 'modal.removed', -> scope.visible = false
        
        scope.$watch 'visible', (value) ->
          
          if value
            
            modal.show()
            
            $timeout -> scope.data.selected_teaser_id = scope.teasers[0].id if ! scope.data.selected_teaser_id? #$timeout is a hack here, without it the radio item won't be checked
          
          else
          
            modal.hide()
            
        scope.hide_modal = -> modal.hide()
        
        update_teaser = -> httpApi.post( attrs.updateTeaserPath.replace( '(action_id)', scope.data.action_id), teaser_id: scope.data.selected_teaser_id )
          
    )
]