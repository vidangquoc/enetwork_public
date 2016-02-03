app.controller('LoggedLayoutCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $rootScope  = $injector.get('$rootScope')
  $location   = $injector.get('$location')
  $window     = $injector.get('$window')
  Auth        = $injector.get('Auth')
  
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
    
  
  $rootScope.nav_bar_visible = true
  
  $rootScope.show_nav_bar =-> $rootScope.nav_bar_visible = true
  
  $rootScope.hide_nav_bar =-> $rootScope.nav_bar_visible = false
  
]);