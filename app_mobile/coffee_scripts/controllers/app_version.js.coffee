app.controller "AppVersionCtrl", ['$scope', '$injector', ($scope, $injector)->
  
  $ionicPlatform = $injector.get('$ionicPlatform')
  
  $ionicPlatform.ready ->
    
    if window.cordova?
      
      window.cordova.getAppVersion (version)->
        
        $scope.app_version = version;
        
    else
      
      $scope.app_version = "On Web";
      
]  