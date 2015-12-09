app.controller 'ProfileCtl', ['$scope', '$http', 'Auth', 'flash', 'Upload', '$timeout', ($scope, $http, Auth , flash, Upload, $timeout) ->
  
  
  Auth.currentUser().then (user)-> $scope.current_user = user
    
  $scope.update = ()->
    
    flash.dismiss(':all')
    
    Upload.upload({
      url: "users/update_profile",
      data: user: $scope.current_user
    }).then( (response) ->
      $scope.current_user = response.data.current_user
      flash.to('update_profile_message').info = response.data.message
    , (error)->
      flash.to('update_profile_message').error = error.data.message if error.status = 422 #Unprocessable Entity
    )  
  
];