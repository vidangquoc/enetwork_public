app.config ["$ionicConfigProvider", ($ionicConfigProvider) ->
  $ionicConfigProvider.views.maxCache(50)
  $ionicConfigProvider.scrolling.jsScrolling(false)
  
  if(!ionic.Platform.grade? || ionic.Platform.grade.toLowerCase != 'a' )
    $ionicConfigProvider.views.transition('none')
    
]