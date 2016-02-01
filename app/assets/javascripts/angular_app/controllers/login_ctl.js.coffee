app.controller 'LoginCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $location = $injector.get('$location')
  Auth      = $injector.get('Auth')
  flash     = $injector.get('flash')
  #$routeParams = $injector.get('$routeParams')
  $stateParams = $injector.get('$stateParams')
  $templateCache = $injector.get('$templateCache')
  console.log $templateCache
  
  init = ->
    go_home() if Auth.isAuthenticated()
  
  $scope.user = {email: $stateParams.email}
  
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