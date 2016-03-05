app.config ["$httpProvider", ($httpProvider) ->
  $httpProvider.defaults.withCredentials = true
]