app.factory 'pushNotificationHandler', ['$injector', ($injector) ->
  
  $rootScope          = $injector.get('$rootScope')
  localStorageService = $injector.get('localStorageService')
  Constants           = $injector.get('Constants')
  httpApi             = $injector.get('httpApi')
  
  class PushNotificationHandler
  
    init: ->
      
      return if !window.PushNotification? #app is running on web view
            
      push = PushNotification.init(
        android:
          senderID: Constants.android_sender_id
        ios:
          alert: 'true'
          badge: true
          sound: 'false'
        windows: {}
      )
          
      push.on 'registration', (data) =>
          
        @send_device_key_to_server(data.registrationId) if @device_key_changed(data.registrationId) || @user_changed()
        
      push.on 'notification', (data) ->              
        
        console.log(data);
        
      push.on 'error', (error) -> serverLogger.log "Push notification error: " + JSON.stringify(error)
        
    device_key_changed: (key)-> @get_stored_device_key().key != key
      
    user_changed: -> @get_stored_device_key().user_id != $rootScope.currentUser.id
        
    get_stored_device_key: -> localStorageService.get('registered_device_key') || {}
          
    send_device_key_to_server: (key) ->
      
      httpApi.post('device_keys', device_key:{user_id: $rootScope.currentUser.id, platform: @get_platform(), key: key, old_key: @get_stored_device_key().key}).then (response) =>
          
        @store_device_key($rootScope.currentUser.id, key)
        
      , (error) ->
        
        serverLogger.log "Error saving device key, errors: " + JSON.stringify(error.data)
    
    store_device_key: (user_id, key)->
      
      localStorageService.set('registered_device_key', {user_id: user_id, key: key})
      
    get_platform: ->
      
      if ionic.Platform.isIOS()
        return "ios"
      else if ionic.Platform.isAndroid()
        return "android"
      else if ionic.Platform.isWebView()
        return "webview"
      else
        return "unknown"
        
  new PushNotificationHandler()
  
]

# APA91bEBmTRYOYCul3fZujK5Izu5qFvnfT5YRNvWXokthcSRajtcsdrUV5l974zTUkngSRg42LfARpPkAKmmq33OuevgmjhkPaqSYHcCs-ZIoCfQxBn9QULwVaEOci6fhK9vK4p1RgbAiRjS8iUCNwmYgAx7PF3GJQ