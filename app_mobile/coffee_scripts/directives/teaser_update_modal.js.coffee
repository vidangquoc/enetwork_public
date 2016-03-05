app.directive 'teaserUpdateModal', [ '$ionicModal', 'httpApi', ($ionicModal, httpApi)->

  restrict: 'E'
  scope:
    visible: '='
    data: '='
    #after_show: '&afterShow'
    #before_hide: '&beforeHide'
    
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
          
          modal[if value then 'show' else 'hide']()
          
        scope.$watch 'data',
          
          -> scope.data.selected_teaser_id = scope.teasers[0].id if scope.data?
    
        
        scope.hide_modal = ->
          
          modal.hide()
        
        update_teaser = ->
          
          httpApi.post( attrs.updateTeaserPath.replace( '(action_id)', scope.data.action_id), teaser_id: scope.data.selected_teaser_id )
          
    )
]