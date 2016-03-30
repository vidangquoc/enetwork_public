app.controller 'TestCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $http = $injector.get('$http')
  $timeout = $injector.get('$timeout')
  invalidPointDetector = $injector.get('invalidPointDetector')
  
  $scope.show_loader = ->
    $scope.loader_shown = true
  
  $scope.hide_loader = ->
    $scope.loader_shown = false
    
  $scope.throw_error = ->
    throw new Error("An Error")
  
  $scope.detect_invalid_point = =>
    invalidPointDetector.detect({})
    
  $scope.fire_an_ajax_request = ->
    
    $scope.firing_request = true
    
    $http.get('/invalid_url').then( (response) ->
      console.log response
    , (error) ->
      console.log error
    ).finally(->
      $scope.firing_request = false
    )
    
  $scope.doRefresh = ->
    console.log('refreshing...')
    $timeout( ( -> $scope.$broadcast('scroll.refreshComplete') ), 2000)
  
  $scope.diff = {}
    
  $scope.diff.source_string = "I am a docmor."
  
  $scope.diff.dest_string = "I'm a doctor"
  
  $scope.diff_it = ->
    
    dmp = new diff_match_patch()
    
    diffs = dmp.diff_main($scope.diff.source_string, $scope.diff.dest_string)
    
    console.log diffs
  
]