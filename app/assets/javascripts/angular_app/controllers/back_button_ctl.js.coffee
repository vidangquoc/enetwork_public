app.controller 'BackButtonCtrl', ['$scope', '$rootScope', '$location', '$window', ($scope, $rootScope, $location, $window) ->
  
  $rootScope.show_back = false
  
  $rootScope.$on '$routeChangeSuccess', ->
    
    $rootScope.show_back = $location.search().show_back? && $location.search().show_back
    
    $rootScope.nav_bar_visible = !$rootScope.show_back
    
  $scope.go_back = -> $window.history.back();
  
]