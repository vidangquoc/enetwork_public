app.controller 'RegisterCtl', ['$scope', '$location', 'Auth', 'flash', ($scope, $location, Auth, flash) ->
  
  $scope.user = {last_name: ''}
  
  $scope.register = ->
    Auth.register($scope.user)
    .then( ->
      $location.path('/confirm_registration')
    , (error)->
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
    )
    
]