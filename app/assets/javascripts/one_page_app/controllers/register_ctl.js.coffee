app.controller 'RegisterCtl', ['$scope', '$location', 'flash', 'Upload', ($scope, $location, flash, Upload) ->
  
  $scope.user = {last_name: ''}
  
  $scope.register = ()->
    
    $scope.registering = true
    flash.dismiss(':all')
    
    Upload.upload({
      url: "users/create_one",
      data: user: $scope.user
    }).then( ->
      $location.path('/remind_confirming_registration')
    , (error)->
      $scope.registering = false
      flash.to('create_user_error').error = error.data.message if error.status = 422 #Unprocessable Entity
    )
    
]