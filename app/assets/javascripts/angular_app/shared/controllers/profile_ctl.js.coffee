app.controller 'ProfileCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  console.log "PROFILE!"      

  $rootScope  = $injector.get('$rootScope')
  Uploader    = $injector.get('Uploader')
  Auth        = $injector.get('Auth')
  flash       = $injector.get('flash')
  httpApi     = $injector.get('httpApi')
  
  httpApi.get('users/' + $rootScope.currentUser.id).then (response) ->
    
    $scope.user = response.data
  
  $scope.update = ()->
    
    flash.dismiss(':all')
    
    $scope.updating = true
    
    Uploader.upload({
      url: "users/update_profile",
      data: user: $scope.user
    }).then( (response) ->
      
      $scope.updating = false
      $scope.user = response.data.current_user
      $rootScope.currentUser = $scope.user
      
      flash.info = response.data.message
      
    , (error)->
      $scope.updating = false
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
    )  
  
]