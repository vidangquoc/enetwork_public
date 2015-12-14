app.controller('NavCtrl', ['$scope', '$rootScope', '$location', '$window', 'Auth', ($scope, $rootScope, $location, $window, Auth) ->
  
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
  
  $scope.$on '$routeChangeSuccess', ->
    
    $rootScope.show_back = $location.search().show_back? && $location.search().show_back
    
  $scope.go_back = -> $window.history.back();
  
]);