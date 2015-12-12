app.controller 'LessonShowCtl', ['$scope', '$routeParams', '$http', '$sce', ($scope, $routeParams, $http, $sce) ->
  
  $http.get('/lessons/' + $routeParams.lesson_id ).then (response)->
    
    $scope.lesson = response.data
    
    $scope.lesson_content = $sce.trustAsHtml($scope.lesson.content)
        
]