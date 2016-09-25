app.factory 'gateKeeper', ['$injector', ($injector) ->
  
  $q        = $injector.get('$q')
  $timeout  = $injector.get('$timeout')
  $state    = $injector.get('$state')
  authentication  = $injector.get('authentication')
  
  class GateKeeper
    
    check: (force_login = true)->
      
      deferred = $q.defer()
                  
      authentication.current_user().then (user)-> #if user has logged in
          
          deferred.resolve() 
          
        , -> # if user has not logged in
          
          if force_login
            
            $timeout -> $state.go('anonymous.login')
          
            deferred.reject()
            
          else
            
            deferred.resolve()

      deferred.promise

  new GateKeeper()
  
]