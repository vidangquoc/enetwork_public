app.config ["$ionicConfigProvider", ($ionicConfigProvider) ->
  $ionicConfigProvider.views.maxCache(50)
  $ionicConfigProvider.scrolling.jsScrolling(false)
  $ionicConfigProvider.views.transition('none');
]