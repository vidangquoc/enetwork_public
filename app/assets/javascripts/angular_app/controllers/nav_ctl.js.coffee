app.controller('NavCtrl', ['$scope', '$rootScope', '$location', 'Auth', ($scope, $rootScope, $location, Auth) ->
  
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
    $location.path('/login')
  
]);