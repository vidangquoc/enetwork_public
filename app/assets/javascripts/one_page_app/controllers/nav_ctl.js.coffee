app.controller('NavCtrl', ['$scope', '$routeParams', 'Auth', 'flash', '$timeout', ($scope, $routeParams, Auth, flash, $timeout) ->
  
  $scope.signedIn = Auth.isAuthenticated;
  
  $scope.logout = Auth.logout;
  
  Auth.currentUser().then( (user)->
    $scope.user = user;
  )
  
  $scope.$on 'devise:new-registration', (e, user)->
    Auth._currentUser = null
  
  $scope.$on 'devise:login', (e, user) ->
    $scope.user = user;

  $scope.$on 'devise:logout', (e, user)->
    $scope.user = {};
    
  $timeout ->
    
    if $routeParams.flash_message?
      
      flash_type = $routeParams.flash_type || 'info'
      
      flash[flash_type] = $routeParams.flash_message
    
  , 1000
    
]);