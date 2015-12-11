app.controller 'TestCtl', ['$scope', '$http', ($scope, $http) ->
  
  $scope.show_loader = ->
    $scope.loader_shown = true
  
  $scope.hide_loader = ->
    $scope.loader_shown = false
  
]