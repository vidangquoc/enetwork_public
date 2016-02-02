app.controller 'FriendsCtrl', ['$scope', '$http', ($scope, $http) ->
  
  $http.get('users/friends').then (response) ->
    $scope.friends = response.data
  
]