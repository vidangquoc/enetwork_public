app.controller 'ProfileCtrl', ['$scope', 'Uploader', 'Auth', 'flash', ($scope, Uploader, Auth , flash) ->
  
  Auth.currentUser().then (user)-> $scope.current_user = user
  
  $scope.update = ()->
    
    flash.dismiss(':all')
    
    $scope.updating = true
    
    Uploader.upload({
      url: "users/update_profile",
      data: user: $scope.current_user
    }).then( (response) ->
      $scope.updating = false
      $scope.current_user = response.data.current_user
      flash.info = response.data.message
    , (error)->
      $scope.updating = false
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
    )  
  
];