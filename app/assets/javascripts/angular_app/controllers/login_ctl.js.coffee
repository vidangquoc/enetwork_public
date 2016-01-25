app.controller 'LoginCtl', ['$scope', '$location', 'Auth', 'flash', '$routeParams', ($scope, $location, Auth, flash, $routeParams) ->
  
  init = ->
    go_home() if Auth.isAuthenticated()
  
  $scope.user = {email: $routeParams.email}
  
  $scope.login = ->
    
    $scope.logging = true
    flash.dismiss(':all')
    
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