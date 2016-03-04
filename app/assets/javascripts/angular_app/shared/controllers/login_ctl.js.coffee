app.controller 'LoginCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $rootScope = $injector.get('$rootScope')
  $state  = $injector.get('$state')
  $stateParams = $injector.get('$stateParams')
  Auth    = $injector.get('Auth')
  flash   = $injector.get('flash')
  serverLogger = $injector.get('serverLogger')
  
  $scope.user = {email: $stateParams.email, password: ''}
  
  $scope.logging = false
  
  $scope.login = ->
    
    flash.dismiss()
    
    $scope.logging = true
    
    Auth.login($scope.user).then (user)->        
      
      reset(true)
      
      $state.go('logged.review')
      
      if $injector.has('pushNotificationManager') #for mobile versions
        
        pushNotificationManager = $injector.get('pushNotificationManager')
        
        pushNotificationManager.register()
      
    .then( (->),(error) ->
      
      reset()
      
      if error.status == 401 #Unauthorized
        flash.error = error.data[0] 
      else
        serverLogger.log("Error when logging user in: " + JSON.stringify(error))
    )
  
  reset = (all) ->
    
    all = all || false
    
    $scope.logging = false
      
    $scope.user.password = ''
    
    $scope.user.email = '' if all
  
  $scope.to_password_recover = -> $state.go('anonymous.recover_password', email: $scope.user.email)
       
]