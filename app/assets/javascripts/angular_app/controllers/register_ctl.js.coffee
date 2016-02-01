app.controller 'RegisterCtrl', ['$scope', '$location', 'flash', 'Upload', ($scope, $location, flash, Upload) ->
  
  $scope.user = {last_name: ''}
  
  $scope.register = ()->
    
    $scope.registering = true
    flash.dismiss(':all')
    
    Upload.upload({
      url: "users",
      data: user: $scope.user
    }).then( ->
      
      flash.next.info = 'Đăng kí thành công, thông tin tài khoản đã được gửi đến email của bạn.'
      
      $location.path('/login').search(email: $scope.user.email)
      
      reset()
      
    , (error)->
      
      $scope.registering = false
      
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
      
    )
  
  reset = ()->
    
    $scope.registering = false
    
    $scope.user = {last_name: ''}  
]