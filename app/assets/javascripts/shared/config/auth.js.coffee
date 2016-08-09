app.config(['AuthProvider', 'Constants', (AuthProvider, Constants)->
    
    AuthProvider.loginPath(Constants.api_endpoint + 'sessions')
    AuthProvider.logoutPath(Constants.api_endpoint + 'sessions/detroy')
    AuthProvider.registerPath(Constants.api_endpoint + 'users')
    
])
