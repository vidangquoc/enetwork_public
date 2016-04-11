app.factory 'soundHandler', [ '$injector', ($injector)->
  
  serverLogger = $injector.get('serverLogger')
  
  class SoundHandler
  
    playing_sound_key: null
    
    options: {}
    
    registered_sounds: {}
    
    sounds: {}
    
    setup: (options = {}) ->  @options = options
      
    play_sound: (sound, callback = null) ->
      
      if @_sound_registered(sound)
        
        callback() if callback?
        
        if @sounds[@playing_sound_key]?
        
          @sounds[@playing_sound_key].pause()
          
          @sounds[@playing_sound_key].currentTime = 0
        
        @sounds[@_sound_key(sound)]?.play()
          
        @playing_sound_key = @_sound_key(sound)
        
        callback() if callback?
        
      else
        
        @register_sound(sound, true, callback)
        
    
    register_sound: (sound, play = false, callback = null) ->
      
      return if @_sound_registered(sound)
      
      @registered_sounds[@_sound_key(sound)] = true
      
      #onload: => @play_sound(sound, callback) if play
    
      audio = new Audio(); 
      audio.src = @options.sound_path.replace('(sound_id)', sound.id).replace('(version)', Date.parse(sound.updated_at)/1000) + '.mp3';
      audio.preload = 'auto';
      audio.mozAudioChannelType = 'content';
            
      @sounds[@_sound_key(sound)] = audio
      
        
    release_all_sounds: -> @sounds = {}
        
    _sound_key: (sound) -> sound.id
      
    _sound_registered: (sound)-> @registered_sounds[@_sound_key(sound)]? && @registered_sounds[@_sound_key(sound)]
    
  new SoundHandler()
  
]  