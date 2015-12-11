app.controller 'LoginCtl', ['$scope', '$location', 'Auth', 'flash', ($scope, $location, Auth, flash) ->
  
  init = ->
    go_home() if Auth.isAuthenticated()
    
  $scope.login = ->
    
    $scope.logging = true
    flash.dismiss()
    
    Auth.login($scope.user)
    .then ->
      go_home()
    .then( (->),(error) ->
      $scope.logging = false
      flash.error = error.data[0]
    )
  
  go_home = ->
    $location.path('/')
  
  init()
  
]