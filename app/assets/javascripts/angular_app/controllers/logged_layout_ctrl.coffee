app.controller('LoggedLayoutCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $state      = $injector.get('$state')
  $rootScope  = $injector.get('$rootScope')
  Auth        = $injector.get('Auth')
    
  $scope.logout = ->
    
    Auth.logout().then( ->
      
      $rootScope.currentUser = {}
      
      $state.go('anonymous.login')
      
    )  
  
  $rootScope.nav_bar_visible = true
  
  $rootScope.show_nav_bar =-> $rootScope.nav_bar_visible = true
  
  $rootScope.hide_nav_bar =-> $rootScope.nav_bar_visible = false
  
]);