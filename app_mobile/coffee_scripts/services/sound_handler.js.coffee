app.factory 'soundHandler', [ '$injector', ($injector)->
  
  return $injector.get('soundHandlerWebTest') if !window.cordova? #app is viewed on browser
  
  $q              = $injector.get('$q') 
  $timeout        = $injector.get('$timeout')
  serverLogger    = $injector.get('serverLogger')
  $cordovaFileTransfer  = $injector.get('$cordovaFileTransfer')
  
  class SoundHandler

    sounds: {}
    
    registered_sounds: {}
    
    points: []
    
    playing_sound_key: null
    
    options: {}
    
    sound_path: ''
    
    setup: (options = {}) ->  
      
      @options = options    
       
    register: (points)  ->
      
      @registered_sounds = {}
      
      @_check_all_sound_media_to_release()
      
      @points = points
      
      @_register_sounds_for_point(point) for point in @points

    
    play: (point, play_example = false) ->
      
      @_play_sound(point, play_example)
      
           
    _register_sounds_for_point: (point) ->
      
      if point.sound_id? && point.sound_id != 0
        
        key = @_sound_key(point)
        
        file_version = Date.parse(point.sound?.updated_at)/1000
        
        file_name = key + "_" + file_version + ".mp3"
            
        url = @options.sound_path.replace('(sound_id)', point.sound_id).replace('(version)',file_version) + '.mp3'
        
        @_register_sound(key, url, file_name)    
                
      if point.main_example? && point.main_example.sound_id? && point.main_example.sound_id != 0
        
        key = @_example_sound_key(point)
        
        file_version = Date.parse(point.main_example.sound?.updated_at)/1000
        
        file_name = key + "_" + file_version + ".mp3"
            
        url = @options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)',file_version) + '.mp3'
        
        @_register_sound(key, url, file_name)    
                     
        
    _register_sound: (key, url, file_name) ->
      
      if @registered_sounds[key]?
        console.log(key + " has been registered")
        return
      else
        @registered_sounds[key] = true
        console.log(key + "has not been registered")
      
      file_path = cordova.file.cacheDirectory + '/' + file_name
      
      @_check_file(cordova.file.cacheDirectory, file_name).then =>          
        
        @sounds[key] = new Media(file_path)
        
      , => $cordovaFileTransfer.download(url, file_path, {}, true).then => @sounds[key] = new Media(file_path)
            
      
    _check_all_sound_media_to_release: ->
      
      @_check_sound_media_to_release(key) for key of @sounds
    
    _check_sound_media_to_release: (key) ->
      
      return if !@sounds[key]?
      
      @sounds[key].getCurrentPosition (position) =>
        
        if position <= 0
          
          @_release_sound_media(key)
          
        else
          
          $timeout =>
            
            @_check_sound_media_to_release(key)
          
          , 5000
        
      , (error) => @_release_sound_media(key)
            
    _release_sound_media: (key)->
      
      @sounds[key].release()
          
      delete @sounds[key]
    
    _play_sound: (point, play_example) ->
      
      sound_key = if play_example == true then @_example_sound_key(point) else @_sound_key(point)
        
      @sounds[@playing_sound_key]?.stop()
      
      @sounds[sound_key]?.play()
        
      @playing_sound_key = sound_key
    
    _sound_key: (point) -> 'sound_' + point.id
      
    _example_sound_key: (point) -> 'example_sound_' + point.id
    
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