app.controller 'ArticleCtl', ['$scope', '$routeParams', '$http', '$sce', ($scope, $routeParams, $http, $sce) ->
  
  $http.get('/articles/' + $routeParams.article_id ).then (response)->
    
    $scope.article = response.data
    
    $scope.article_content = $sce.trustAsHtml($scope.article.content)
        
]