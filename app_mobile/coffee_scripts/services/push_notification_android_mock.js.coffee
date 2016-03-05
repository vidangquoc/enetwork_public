app.factory 'pushNotificationAndroidMock',['$injector', ($injector) ->
  
  $rootScope  = $injector.get('$rootScope')
  $q          = $injector.get('$q')
  $timeout    = $injector.get('$timeout')
  localStorageService = $injector.get('localStorageService')
  
  class PushNotificationAndroidMock
    
    register: ->
      
      defered = $q.defer() 
      
      $timeout(=>
        
        if Math.random() < 0.9
          
          defered.resolve("Randomly succeeded")
          
          $timeout =>
            @send_register_notification()
          , 500
          
        else
          
          defered.reject("Randomly failed")
        
      , 500)
      
      defered.promise
      
    
    send_random_notification: ->
      
      notification = null
      
      if Math.random() < 0.5
        
        notification = @message_notification()
        
      else
        
        notification = @error_notification()
      
      $rootScope.$broadcast('$cordovaPush:notificationReceived', notification)
      
      $timeout =>
        @send_random_notification()
      , Math.ceil(Math.random()*10000) + 50000
    
    
    send_register_notification: ->
      
      $rootScope.$broadcast('$cordovaPush:notificationReceived', @register_notification())
    
        
    register_notification: ->
      
      device_key = localStorageService.get('device_key')
      
      if ! device_key?
        
        device_key = 'android_' + Math.random()
        
        localStorageService.set('device_key', device_key)
      
      {
        event: 'registered'
        
        regid: device_key
      }
      
    
    message_notification: ->
      
      event: 'message'
      
      message: 'A message from cordova push mock for android'
      
      msgcnt: Math.ceil(Math.random()*100)
      
    
    error_notification: ->
      
      event: 'error'
      
      msg: 'An error from cordova push mock for android'
  
  service = new PushNotificationAndroidMock()
  
  $timeout ->
    service.send_random_notification()
  , 1000
  
  service
  
]  