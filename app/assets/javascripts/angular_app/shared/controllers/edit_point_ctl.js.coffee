app.controller 'EditPointCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  httpApi   = $injector.get('httpApi')
  flash     = $injector.get('flash')
  $stateParams = $injector.get('$stateParams')
  
  point_id = $stateParams.point_id
  
  httpApi.get('points/types').then (response) ->
    
    $scope.point_types = response.data
  
  httpApi.get('points/' + point_id + '/edit').then (response)->
    
    $scope.point = response.data
    
    console.log $scope.point
    
    $scope.point.main_example_attributes = {}
    
    $scope.point.main_example_attributes.content = $scope.point.main_example.content
    
    $scope.point.main_example_attributes.meaning = $scope.point.main_example.meaning
  
  $scope.submit = ->
    
    flash.dismiss(':all')
    
    $scope.saving = true
    
    httpApi.put("points/" + point_id, point: $scope.point).then( (response) ->
      
      $scope.saving = false
      
      flash.info = response.data.message
      
    , (error)->
      
      $scope.saving = false
      
      flash.error = error.data.message if error.status = 422 #Unprocessable Entity
    )
    
]    