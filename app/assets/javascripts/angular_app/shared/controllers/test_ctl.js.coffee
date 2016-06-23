app.controller 'TestCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $http = $injector.get('$http')
  $timeout = $injector.get('$timeout')
  invalidPointDetector = $injector.get('invalidPointDetector')
  exampleAlternativeParser = $injector.get('exampleAlternativeParser')
  
  #console.log exampleAlternativeParser.parse("Ta la {dai | ca | ta} dai ca la {ta | dai | ca}")
  console.log exampleAlternativeParser.parse("Ta la dai ca")
  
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
  
  #$scope.source = "i am a doctor, she is an architect. Are you a student?"
  $scope.source = "he doesn't know why you're settling bottle"
  
  $scope.dest = "I am a doctor, she is a architect Are you an student?"  
    
  #$scope.dests = ["I am a doctor, she is a architect Are you an student?"]
  $scope.dests = ["I love you 373 times more than I can say"]
  
  $scope.test = {}
    
  $scope.test.s_model = 'AAA'
  
  $scope.content = "I love her more than {...} can say"
  
  $scope.answer = 'AA'
  
]