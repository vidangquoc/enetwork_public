'use strict'

app.factory 'gateKeeper', ['$q', '$timeout', '$location', '$route', 'Auth', ($q, $timeout, $location, $route, Auth) ->
  
  class GateKeeper
    
    check: ->
      
      deferred = $q.defer()
                  
      if @current_route_allows_anonymous() #current route allows anonymous access
        
        deferred.resolve()
        
      else
        
        Auth.currentUser().then (user)-> #if user has logged in
            
            deferred.resolve() 
            
          , -> # if user has not logged in
            
            $timeout -> $location.url('/login')
            
            deferred.reject 
                    
      deferred.promise
      
      
    current_route_allows_anonymous: ->
      
      current_route = $route.current.$$route
      
      current_route.allow_anonymous? && current_route.allow_anonymous
      
  
  new GateKeeper()
  
] 