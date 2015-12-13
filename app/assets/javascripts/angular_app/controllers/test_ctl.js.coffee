app.controller 'TestCtl', ['$scope', '$http', 'invalidPointDetector', ($scope, $http, invalidPointDetector) ->
  
  $scope.show_loader = ->
    $scope.loader_shown = true
  
  $scope.hide_loader = ->
    $scope.loader_shown = false
    
  $scope.throw_error = ->
    throw new Error("An Error")
  
  $scope.detect_invalid_point = =>
    invalidPointDetector.detect({})
  
]