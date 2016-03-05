app.factory 'pushNotificationCommon', ['$injector', ($injector) ->
  
  $rootScope   = $injector.get('$rootScope')
  httpApi      = $injector.get('httpApi')
  localStorageService = $injector.get('localStorageService')
  serverLogger = $injector.get('serverLogger')
  $ionicPlatform = $injector.get('$ionicPlatform')
  date = $injector.get('date')
  
  class PushNotificationCommon

    save_device_key: (platform, key, force_save) ->
      
      console?.log 'Saving device key'
      
      force_save = force_save || false
      
      if !@already_registered_for_current_user(key) || force_save
        
        console?.log 'Saving device key to server'
        
        @send_device_key_to_server($rootScope.currentUser?.id, platform, key, @get_device_key()?.key)
        
      else
        
        @store_device_key($rootScope.currentUser?.id, platform, key) #update valid time
    
    already_registered_for_current_user: (key)->
      
      device_key = @get_device_key()
      
      device_key? && $rootScope.currentUser?.id == device_key.user_id && key == device_key.key
    
    give_device_key_to_current_user: ->
      
      device_key = @get_device_key()
      
      @send_device_key_to_server($rootScope.currentUser?.id, device_key.platform, device_key.key, @get_device_key()?.key)
      
    current_user_matches_registered_user: ->

      @get_device_key()? && $rootScope.currentUser?.id == @get_device_key()?.user_id
      
    already_registered: -> @get_device_key()?
    
    device_key_expired: ->
            
      date.current_timestamp() > @get_device_key().valid_until
      
    get_device_key: -> localStorageService.get('registered_device_key')
    
    store_device_key: (user_id, platform, key)->
      
      console?.log 'storing device key to local storage'
      
      localStorageService.set('registered_device_key', {user_id: user_id, platform: platform, key: key, valid_until: date.add_days(date.current_timestamp(), 10)})
    
    send_device_key_to_server: (user_id, platform, key, old_key) ->
      
      old_key = old_key || null
      
      httpApi.post('device_keys', device_key:{user_id: user_id, platform: platform, key: key, old_key: old_key}).then (response) =>
          
        @store_device_key(user_id, platform, key)
        
      , (response) ->
        
        serverLogger.log "Error saving device key, errors: " + JSON.stringify(response.data)
      
    
  new PushNotificationCommon()
  
]
    