app.config(['flashProvider', 'AuthProvider', (flashProvider, AuthProvider)->
    
    flashProvider.errorClassnames.push("alert-danger")
    flashProvider.warnClassnames.push("alert-warning")
    flashProvider.infoClassnames.push("alert-info")
    flashProvider.successClassnames.push("alert-success")
    
    AuthProvider.loginPath('sessions/create_new.json')
    AuthProvider.logoutPath('signout.json')
    AuthProvider.registerPath('users/create_one.json')
    
])

app.config ["$httpProvider", ($httpProvider) ->
  
  $httpProvider.defaults.useXDomain = true;
  delete $httpProvider.defaults.headers.common["X-Requested-With"];
  $httpProvider.defaults.headers.common["Accept"] = "application/json";
  $httpProvider.defaults.headers.common["Content-Type"] = "application/json";

]


