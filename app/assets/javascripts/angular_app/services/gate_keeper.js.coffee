app.factory 'gateKeeper', ['$injector', ($injector) ->
  
  $q        = $injector.get('$q')
  $timeout  = $injector.get('$timeout')
  $state    = $injector.get('$state')
  Auth      = $injector.get('Auth')
  $rootScope = $injector.get('$rootScope')
  
  class GateKeeper
    
    check: ->
      
      deferred = $q.defer()
                  
      Auth.currentUser().then (user)-> #if user has logged in
          
          $rootScope.currentUser = user
             
          deferred.resolve() 
          
        , -> # if user has not logged in
          
          $timeout -> $state.go('anonymous.login')
          
          deferred.reject

      deferred.promise

  new GateKeeper()
  
]