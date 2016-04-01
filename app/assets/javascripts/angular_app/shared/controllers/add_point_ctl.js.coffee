app.controller 'AddPointCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  $window   = $injector.get('$window')
  httpApi   = $injector.get('httpApi')
  flash     = $injector.get('flash')
  
  $scope.point = {content: '', main_example_attributes: {content: ''}}
  
  httpApi.get('points/types').then (response) ->
    
    $scope.point_types = response.data
  
  $scope.submit = ->
    
    flash.dismiss(':all')
    
    $scope.saving = true
    
    httpApi.post("points",point: $scope.point).then( (response) ->
      
      $scope.saving = false
      
      flash.info = response.data.message
      
      reset()
      
    , (error)->
      
      $scope.saving = false
      
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
    )
    
  $scope.go_back = -> $window.history.back()
    
  reset = ->
    
    $scope.point = {content: '', main_example_attributes: {content: ''}}
    
]    