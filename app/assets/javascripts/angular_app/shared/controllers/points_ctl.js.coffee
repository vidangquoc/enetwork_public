app.controller 'PointsCtrl', ['$scope', '$injector', ($scope, $injector) ->
  
  httpApi     = $injector.get('httpApi')
  $location   = $injector.get('$location')
  localStorageService = $injector.get('localStorageService')
  platform    = $injector.get('platform')
  
  localStorageService.bind($scope, "search", {search_in: 'all', content: ''} )
  $scope.result = {}
    
  if platform.is_mobile_app
    
    $scope.set_search_in = (search_in) ->
      
      $scope.search.search_in = search_in
      
      $scope.do_search()
        
  httpApi.get('points/types').then (response) ->
    
    $scope.point_types = response.data
  
  $scope.do_search = ->
    
    $scope.searching = true
    
    httpApi.get('points', { params: $scope.search}).then((response) ->
      
      $scope.result.points = response.data
      
    ).finally -> $scope.searching = false
  
  $scope.add_point_to_bag = (point)->
    
    $scope.adding_point = point
    
    httpApi.post('users/add_point_to_bag', {point_id: point.id}).then ->
      
      point.is_in_bag = true
      
    .finally -> $scope.adding_point = null
    
  $scope.remove_point_from_bag = (point)->
    
    $scope.removing_point = point
    
    httpApi.put('users/remove_point_from_bag', point_id: point.id).then ->
      
      point.is_in_bag = false
      
    .finally -> $scope.removing_point = null
    
  $scope.destroy = (point) ->
    
    $scope.destroying_point = point
    
    httpApi.delete('points/' + point.id).then ->
      
      $scope.result.points.splice($scope.result.points.indexOf(point), 1)
      
    .finally -> $scope.destroying_point = null
    
  $scope.edit = (point) -> $location.url('edit_point?point_id=' + point.id)
    
  $scope.add_new_point = -> $location.url('add_point?content=' + $scope.search.content)
    
  $scope.do_search()
  
]

