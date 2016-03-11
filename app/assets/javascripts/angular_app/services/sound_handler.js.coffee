app.factory 'soundHandler', [ '$injector', ($injector)->
  
  serverLogger = $injector.get('serverLogger')
  
  class SoundHandler

    @sounds: {}
    
    points: []
    
    playing_sound_id: null
    
    loaded_sound_count: 0
    
    options: {}
    
    sound_path: ''
    
    setup: (options = {}) ->  
      
      @options = options
      
      soundManager.setup
      
        url: @options.swf_files_path
        
        debugMode: false
        
        flashVersion: 9
        
        onready: =>
                             
          if not soundManager.supported()
          
            serverLogger('SoundManager2: Sound is not supported')
            
          else
          
            @options.onready() if @options.onready?    
        
      
    register: (points)  ->
        
      @loaded_sound_count = 0
          
      @points = points
      
      if ! this._use_howler()
      
        for point in @points
                 
          this._sound_loaded() if soundManager.getSoundById('sound_' + point.id)?
       
                      
      for point in @points
      
        if this._use_howler()
          
          this._register_sound_howler(point)
          
        else
        
          if ! soundManager.getSoundById('sound_' + point.id)?
          
            this._register_sound_sm2(point)
    
    
    play: (point, play_example = false) -> if this._use_howler() then this._play_sound_howler(point, play_example) else this._play_sound_sm2(point, play_example)
      
           
    _register_sound_howler: (point) ->
      
      if point.sound_id? && point.sound_id != 0
    
        SoundHandler.sounds['sound_' + point.id] = new Howl
        
          urls: [@options.sound_path.replace('(sound_id)', point.sound_id).replace('(version)', Date.parse(point.sound?.updated_at)/1000) + '.mp3']
          
          autoplay: false
          
          onload: => this._sound_loaded()
          
          onloaderror: => this._sound_loaded()
      
      if point.main_example? && point.main_example.sound_id? && point.main_example.sound_id != 0
             
        SoundHandler.sounds['example_sound_' + point.id] = new Howl
        
          urls: [@options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)', Date.parse(point.main_example.sound?.updated_at)/1000) + '.mp3']
          
          autoplay: false
          
          onload: => this._sound_loaded()
          
          onloaderror: => this._sound_loaded()
    
    
    _register_sound_sm2: (point) ->                
      
      auto = if @options.auto_load? then @options.auto_load else true
      
      if point.sound_id? && point.sound_id != 0
                
        soundManager.createSound
              
          id: 'sound_' + point.id
          
          url: @options.sound_path.replace('(sound_id)', point.sound_id).replace('(version)', Date.parse(point.sound?.updated_at)/1000) + '.mp3'  
          
          autoLoad: auto
          
          autoPlay: auto
          
          volume: 0
          
          onload: => this._sound_loaded()
      
      if point.main_example? && point.main_example.sound_id? && point.main_example.sound_id != 0
          
          soundManager.createSound
                
            id: 'example_sound_' + point.id
            
            url: @options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)', Date.parse(point.main_example.sound.updated_at)/1000) + '.mp3'
            
            autoLoad: auto
            
            autoPlay: auto
            
            volume: 0
            
            onload: => this._sound_loaded()  
        
    
    _sound_loaded: ->
    
      @loaded_sound_count += 1
      
      @options['onregistering']?( this._sound_loaded_percent() )
           
      @options['onregistered']?() if this._all_sounds_loaded()
    
    
    _sound_loaded_percent: -> ( @loaded_sound_count/@points.length )*100
    
    
    _all_sounds_loaded: -> @loaded_sound_count == @points.length
    
            
    _play_sound_howler: (point, play_example) ->
      
      sound_id = if play_example == true then 'example_sound_' + point.id else 'sound_' + point.id
        
      SoundHandler.sounds[@playing_sound_id]?.stop()
      
      SoundHandler.sounds[sound_id].play()
      
      @playing_sound_id = sound_id
      
    
    _play_sound_sm2: (point, play_example) ->    
      
      sound_id = if play_example == true then 'example_sound_' + point.id else 'sound_' + point.id    
          
      soundManager.stop(@playing_sound_id) if @playing_sound_id?       
      
      sound = soundManager.getSoundById(sound_id)       
      
      @playing_sound_id = sound_id
      
      sound.play(volume:100)
    
    
    _use_howler: ->
      
      return false
      
      #this._browser_support_audio() && this._browser_can_play_mp3()
    
    
    _browser_support_audio: -> AudioContext? || webkitAudioContext? || Audio?
    
      
    _browser_can_play_mp3: ->  !! new Audio().canPlayType('audio/mpeg;').replace(/^no$/,'')
      
  
  new SoundHandler()
  
]  