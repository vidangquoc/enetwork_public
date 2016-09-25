app.directive 'trackAction',[ 'actionTracker', (actionTracker) ->
  
    restrict: 'A'
    
    #scope:
    #  actionData: '@'
    
    link: (scope, element, attrs) ->          
      
      element.on "click", ->
        
        actionTracker.track({action: attrs.trackAction, action_data: attrs.actionData})
        
]