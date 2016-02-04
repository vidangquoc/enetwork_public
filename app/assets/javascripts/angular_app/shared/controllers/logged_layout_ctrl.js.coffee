app.controller('LoggedLayoutCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  platform    = $injector.get('platform')
  $state      = $injector.get('$state')
  $rootScope  = $injector.get('$rootScope')
  Auth        = $injector.get('Auth')
  $window     = $injector.get('$window')
    
  $scope.logout = ->
    
    if platform.is_mobile_app()
      
      $injector.get('$ionicLoading').show({
        template: '<ion-spinner></ion-spinner>'
      })
    
    Auth.logout().then( ->
      
      if platform.is_mobile_app()
        
        $injector.get('$ionicLoading').hide()
        
        $injector.get('pushNotificationManager').unregister_events()
      
      $rootScope.currentUser = {}
      
      $state.go('anonymous.login')
      
      $window.location.reload(true)
      
    )
  
  if platform.is_web_app()
  
    $rootScope.nav_bar_visible = true
    
    $rootScope.show_nav_bar =-> $rootScope.nav_bar_visible = true
    
    $rootScope.hide_nav_bar =-> $rootScope.nav_bar_visible = false
  
]);