#= require howler-1.1.7
#= require soundmanager2-jsmin
#= require ../user_points/review/sound_handler

'use strict'

$ = jQuery 

$ ->
  
  sound_handler = new SoundHandler
    
      sound_path: sound_path
      
      auto_load: false
      
      onready: ->               
        
        sound_handler.register(points)
  
    
  $(".point_sound").click (event)->
    
    point_id = $(event.target).data('point-id')
    
    point = (p for p in points when p.id is point_id).pop()
    
    sound_handler.play(point)
    
  
  $(".point_example_sound").click (event)->
    
    point_id = $(event.target).data('point-id')
    
    point = (p for p in points when p.id is point_id).pop()
    
    sound_handler.play(point, true)
    
    
  $(".tab_item").click (event) ->
    
    event.preventDefault()
       
    $(".tab_item").closest('li').removeClass('active')
    
    $(event.target).blur().closest('li').addClass('active')
   
    $(".tab_content").hide()
    
    $("#" + $(event.target).data('content-id')).show()
    
  $('[data-toggle="tooltip"]').tooltip()
    
   
    
    