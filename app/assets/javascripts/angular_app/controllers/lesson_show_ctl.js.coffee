app.controller 'LessonShowCtrl', ['$scope', '$routeParams', '$http', ($scope, $routeParams, $http) ->
  
  $http.get('/lessons/' + $routeParams.lesson_id ).then (response)->
    
    $scope.lesson = response.data
        
]