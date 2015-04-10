#= require howler-1.1.7
#= require soundmanager2-jsmin
#= require ../user_points/review/sound_handler
#= require ./content

#= require ./vocabulary

#= require ../user_points/review/review_tracker
#= require ./learn_vocabulary

#= require ./exercise


'use strict'

$ = jQuery 

$ ->  
  
  $(".tab_item").click (event) ->
    
    event.preventDefault()
       
    $(".tab_item").closest('li').removeClass('active')
    
    $(event.target).blur().closest('li').addClass('active')
   
    $(".tab_content").hide()
    
    $("#" + $(event.target).data('content-id')).show()
    
  $('#view_exercise_result_btn').click -> $('a[data-content-id=exercise]').click()
  
  initializeBeloved()
  
window.showBeloved = ->
  
  $(".tab_content").hide()
  
  $('#beloved').show()
  
  $('#view_exercise_result_btn').hide()
  
  
  
  
    
    
    