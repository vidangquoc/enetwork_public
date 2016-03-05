app.factory 'pushNotificationAndroid', ['$injector', ($injector) ->
  
  $rootScope   = $injector.get('$rootScope')
  serverLogger = $injector.get('serverLogger')
  pushNotificationCommon = $injector.get('pushNotificationCommon')
  Constants    = $injector.get('Constants')
  $cordovaPush = if $rootScope.push_notification_test then $injector.get('pushNotificationAndroidMock') else $injector.get('$cordovaPush')
  
  class PushNotificationAndroid
  
    events_unregistering_handler: null
    
    register_key: ->
          
      $cordovaPush.register("senderID": Constants.android_sender_id).then (result) ->
        
        serverLogger.log "Register push notification succeeded on android (senderId: " + Constants.android_sender_id + ") : " + result
        
      , (error) ->
        
        serverLogger.log "Error registering push notification on android: " + error
    
    register_events: ->
        
      @events_unregistering_handler = $rootScope.$on '$cordovaPush:notificationReceived', (event, notification) ->          
          
        switch notification.event
          
          when 'registered'
            
            if notification.regid.length > 0
              
              serverLogger.log("Getting registration id: " + notification.regid)
              
              pushNotificationCommon.save_device_key('android', notification.regid)
              
          when 'message'
            
            console.log JSON.stringify(notification)
                      
            if(notification.foreground) #get the notification when the application is on the foreground
              
            else #get the notification when the application is on the background or is closed
            
          when 'error'
            
            serverLogger.log 'GCM error = ' + JSON.stringify(notification)
            
          else
            
            serverLogger.log 'An unknown GCM event has occurred'      
      
    unregister_events: ->
      
      @events_unregistering_handler() if @events_unregistering_handler?
      
  new PushNotificationAndroid()
    
]