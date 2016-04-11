app.factory 'soundHandler', [ '$injector', ($injector)->
  
  #return $injector.get('soundHandlerWebTest') if !window.cordova? #app is viewed on browser
  
  $q              = $injector.get('$q') 
  $timeout        = $injector.get('$timeout')
  serverLogger    = $injector.get('serverLogger')
  $cordovaFileTransfer  = $injector.get('$cordovaFileTransfer')
  
  class SoundHandler
  
    sounds: {}
    
    registered_sounds: {}
    
    playing_sound_key: null
    
    options: {}
    
    setup: (options = {}) -> @options = options
    
    play_sound: (sound, callback) ->
      
      if @_sound_registered(sound)
      
        key = @_sound_key(sound)
        
        @sounds[@playing_sound_key]?.stop()
        
        @sounds[key]?.play()
        
        @playing_sound_key = key 
        
        callback() if callback?
        
      else
        
        @register_sound(sound, true, callback)            
      
    
    register_sound: (sound, play = false, callback = null) ->
      
      return if @_sound_registered(sound)
      
      key = @_sound_key(sound)
      
      @registered_sounds[key] = true
      
      file_version = Date.parse(sound.updated_at)/1000
      
      file_name = key + "_" + file_version + ".mp3"
          
      url = @options.sound_path.replace('(sound_id)', sound.id).replace('(version)',file_version) + '.mp3'
      
      file_path = cordova.file.cacheDirectory + '/' + file_name
      
      @_check_file(cordova.file.cacheDirectory, file_name).then =>          
        
        @sounds[key] = new Media(file_path)
        
        @play_sound(sound, callback) if play            
        
      , => $cordovaFileTransfer.download(url, file_path, {}, true).then =>
        
        @sounds[key] = new Media(file_path)
        
        @play_sound(sound, callback) if play
        
    release_all_sounds: (stop_playing_sound = false) ->
      
      @registered_sounds = {}
      
      @_check_sound_media_to_release(key, stop_playing_sound) for key of @sounds
    
    _check_sound_media_to_release: (key, stop_playing_sound) ->
      
      return if !@sounds[key]?
      
      @sounds[key].getCurrentPosition (position) =>
        
        if position <= 0 || stop_playing_sound
          
          @_release_sound_media(key)
          
        else
          
          $timeout =>
            
            @_check_sound_media_to_release(key, stop_playing_sound)
          
          , 5000
        
      , (error) => @_release_sound_media(key)
            
    _release_sound_media: (key)->
      
      @sounds[key]?.release()
          
      delete @sounds[key]        
        
    _sound_key: (sound) -> sound.id
      
    _sound_registered: (sound)-> @registered_sounds[@_sound_key(sound)]? && @registered_sounds[@_sound_key(sound)]
      
    _check_file: (path, file)->
      
      q = $q.defer()
      
      if /^\//.test(file)
        q.reject 'directory cannot start with /'
      try
        directory = path + file
        $window.resolveLocalFileSystemURL directory, ((fileSystem) ->
          if fileSystem.isFile == true
            q.resolve fileSystem
          else
            q.reject
              code: 13
              message: 'input is not a file'
          return
        ), (error) ->
          error.message = "Error with code: " + error.code
          q.reject error
          return
      catch err
        err.message = "Error with code: " + err.code
        q.reject err
        
      q.promise
    
  new SoundHandler()
  
]  