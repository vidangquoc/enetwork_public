#app.run ['$ionicPlatform', '$injector', ($ionicPlatform, $injector) ->
#  
#  serverLogger = $injector.get('serverLogger')
#  
#  $ionicPlatform.ready ->
#    
#    if ionic.Platform.isIOS()
#      
#      serverLogger.log "App is viewed on IOS"
#    
#    else if ionic.Platform.isAndroid()
#      
#      serverLogger.log "App is viewed on Android"
#      
#      $injector.get('androidPushNotification').register()
#      
#    else if ionic.Platform.isWebView()
#      
#      serverLogger.log "App is viewed on web"
#      
#    else
#      
#      $injector.get('androidPushNotification').register(true)
#      
#      #serverLogger.log("Unsupported Device")
#        
#]    
