app.config(['AuthProvider', (AuthProvider)->

    AuthProvider.loginPath('sessions')
    AuthProvider.logoutPath('sessions/detroy')
    AuthProvider.registerPath('users/create')
    
])

app.config ['flashProvider', (flashProvider)->

  flashProvider.errorClassnames.push("alert-danger")
  flashProvider.warnClassnames.push("alert-warning")
  flashProvider.infoClassnames.push("alert-info")
  flashProvider.successClassnames.push("alert-success")
  
]

app.config ["$httpProvider", ($httpProvider) ->
  
  $httpProvider.defaults.useXDomain = true;
  delete $httpProvider.defaults.headers.common["X-Requested-With"];
  $httpProvider.defaults.headers.common["Accept"] = "application/json";
  $httpProvider.defaults.headers.common["Content-Type"] = "application/json";

]




