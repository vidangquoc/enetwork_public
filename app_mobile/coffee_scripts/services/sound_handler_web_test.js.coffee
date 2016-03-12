app.factory 'soundHandlerWebTest', [ '$injector', ($injector)->
  
  class SoundHandlerWebTest

    sounds: {}
    
    points: []
    
    playing_sound_key: null
    
    loaded_sound_count: 0
    
    options: {}
    
    sound_path: ''
    
    setup: (options = {}) ->  
      
      @options = options    
      
    register: (points)  ->
      
      @_release_all_registered_sounds()
        
      @loaded_sound_count = 0
          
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
        
        @_register_sound(key, url)    
                
      if point.main_example? && point.main_example.sound_id? && point.main_example.sound_id != 0
        
        key = @_example_sound_key(point)
        
        file_version = Date.parse(point.main_example.sound?.updated_at)/1000
        
        file_name = key + "_" + file_version + ".mp3"
            
        url = @options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)',file_version) + '.mp3'
        
        @_register_sound(key, url)    
                     
        
    _register_sound: (key, url) ->
      
      audio = new Audio(); 
      audio.src = url;
      audio.preload = 'auto';
      audio.mozAudioChannelType = 'content';
            
      @sounds[key] = audio
    
    _play_sound: (point, play_example) ->
      
      sound_key = if play_example == true then @_example_sound_key(point) else @_sound_key(point)
        
      if @sounds[@playing_sound_key]?
        
        @sounds[@playing_sound_key].pause()
        
        @sounds[@playing_sound_key].currentTime = 0
      
      @sounds[sound_key]?.play()
        
      @playing_sound_key = sound_key
    
    _sound_key: (point) -> 'sound_' + point.id
    
    _example_sound_key: (point) -> 'example_sound_' + point.id  
  
    _release_all_registered_sounds: -> delete @sounds[key] for key of @sounds
    
  new SoundHandlerWebTest()
  
]  