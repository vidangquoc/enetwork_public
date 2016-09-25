app.factory 'actionTracker', ['$injector', ($injector) ->
  
  httpApi     = $injector.get('httpApi')
  date  = $injector.get('date')
  
  class ActionTracker
  
    track: (action)->
      
      action.action_time =  date.current_timestamp()
      
      httpApi.post("user_ui_actions", user_ui_action: action)
  
  new ActionTracker()
  
]