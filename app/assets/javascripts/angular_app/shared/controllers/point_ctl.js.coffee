app.controller 'PointCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  httpApi   = $injector.get('httpApi')
  flash     = $injector.get('flash')
  $stateParams = $injector.get('$stateParams')
  
  point_id = $stateParams.point_id
  $scope.edit_mode = point_id?
  
  if $scope.edit_mode
    
    httpApi.get('points/' + point_id + '/edit').then (response)->
      
      $scope.point = response.data
      
      console.log $scope.point
      
      $scope.point.main_example_attributes = {}
      
      $scope.point.main_example_attributes.content = $scope.point.main_example.content
      
      $scope.point.main_example_attributes.meaning = $scope.point.main_example.meaning
      
  else
    
    $scope.point = {content: $stateParams.content, main_example_attributes: {content: ''}}

  httpApi.get('points/types').then (response) -> $scope.point_types = response.data
  
  $scope.submit = ->
    
    flash.dismiss(':all')
    
    $scope.saving = true
    
    url =  "points/" + if $scope.edit_mode then point_id else ''
    
    method = if $scope.edit_mode then 'put' else 'post'
    
    httpApi(
      url: url,
      method: method;
      data: {point: $scope.point}
    ).then( (response) ->
      
      flash.info = response.data.message
      
      reset() if !$scope.edit_mode
      
    , (error)->
      
      console.log error.status
      
      flash.error = error.data.message if error.status == 422 || error.status == 401 #Unprocessable Entity, Unauthorized
      
    ).finally ->
      
      $scope.saving = false
    
    
  reset = ->
    
    $scope.point = {content: '', main_example_attributes: {content: ''}}
    
]    