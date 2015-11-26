app.controller 'LoginCtl', ['$scope', '$location', 'Auth', 'flash', ($scope, $location, Auth, flash) ->
  
  init = ->
    go_home() if Auth.isAuthenticated()
    
  $scope.login = ->
    Auth.login($scope.user)
    .then( -> go_home())
    .then( (response) ->
      console.log "nothing"
    ,(error) ->
      flash.error = error.data[0]
    )
  
  go_home = ->
    $location.path('/')
  
  init()
  
]