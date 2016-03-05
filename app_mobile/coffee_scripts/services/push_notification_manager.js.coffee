app.factory 'pushNotificationManager', ['$injector', ($injector) ->
  
  $ionicPlatform  = $injector.get('$ionicPlatform')
  $timeout        = $injector.get('$timeout')
  $rootScope      = $injector.get('$rootScope')
  serverLogger    = $injector.get('serverLogger')
  Constants       = $injector.get('Constants')
  pushNotificationCommon = $injector.get('pushNotificationCommon')
  
  class PushNotificationManager
    
    key_registering_timeout_id: null
    
    events_registered: false
    
    push_notification_service: null
        
    register: ->
      
      @push_notification_service = @get_push_notification_service()
    
      $ionicPlatform.ready =>
        
        console?.log 'start notification push'
        
        if ! @events_registered
          
          console?.log 'Registering events'
          
          @push_notification_service?.register_events()
          
          @events_registered = true
          
        # If the device has not been registered, register it
        # If the device has been registered, but the device key has expired, re-register it
        # If the device has been registered, but a different user is logging, update user_id on server            
        
        if ( !pushNotificationCommon.already_registered() || pushNotificationCommon.device_key_expired() || Constants.run_on_test_device )
          
          console?.log 'start registering device key'
          
          $timeout(@key_registering_timeout_id) if @key_registering_timeout_id?
          
          @key_registering_timeout_id = $timeout( ( => @push_notification_service?register_key() ), 3000)
          
        else if !pushNotificationCommon.current_user_matches_registered_user()
          
          console?.log 'Assigning current key to current user'
          
          pushNotificationCommon.give_device_key_to_current_user()
    
    unregister_events: ->
      
      console?.log "Unregistering events"
      
      @push_notification_service?.unregister_events()
      
      @events_registered = false  
    
    get_push_notification_service: ->
      
      if ionic.Platform.isIOS()
              
        serverLogger.log "App is viewed on IOS"
      
      else if ionic.Platform.isAndroid()
        
        serverLogger.log "App is viewed on Android"
        
        $injector.get('pushNotificationAndroid')
        
      else if ionic.Platform.isWebView()
        
        serverLogger.log "App is viewed on web"
        
      else
        
        $rootScope.push_notification_test = true
        $injector.get('pushNotificationAndroid')
      
  
  new PushNotificationManager()
            
]    