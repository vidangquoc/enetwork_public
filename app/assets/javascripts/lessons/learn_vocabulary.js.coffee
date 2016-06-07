#= require jquery.powertip/jquery.powertip
#= require user_points/review/review_tracker
#= require ../user_points/review/sound_handler
#= equire shared/beloved

'use strict'

$ = jQuery 

$ ->  
      
  initialize_point_choosing show_points_for_choosing()
  
  #initializeBeloved()
      
      
initialize_point_choosing = (valid_points)->
  
  window.sound_handler = new SoundHandler
    
      sound_path: sound_path
      
  sound_handler.register(valid_points)
  
  $('#choose_all_points').on 'change', -> $('.choosing_point').prop 'checked', $(this).prop('checked')
    
  $('.choosing_point').on 'change', -> $('#choose_all_points').prop('checked', $('.choosing_point:checked').length == $('.choosing_point').length)
    
    
  $('#point_choosing_confirm_btn').on 'click', ->
    
    chosen_ids = $('.choosing_point:checked').map -> $(this).data('id')
    
    if chosen_ids.length > 0
      
      $('#point_chosing_canvas, #learning_canvas').toggle()
      
      initialize_learning(point for point in valid_points when point.id in chosen_ids)
      
    else
      
      $('#poin_choosing_notice').show()
  
    
initialize_learning = (chosen_points)->
  
  window.index_tracker = new ReviewTracker(chosen_points, show_turn_finish_alert)
  
  show_point index_tracker.current_point()
  
  $('#learn_vocabulary_form').submit (event)-> event.preventDefault()
   
  $('#remind_btn').powerTip
  
    manual: true,
    
    placement: 'nw-alt'
    
    fadeInTime: 0
       
    smartPlacement: true
    
  . data 'powertip', ->
    
    current_point = index_tracker.current_point()
    
    pronunciation = if current_point.pronunciation? then "/" + current_point.pronunciation + "/" else ''
    
    content = if current_point.split_content? && current_point.split_content != '' then current_point.split_content else current_point.content
    
    content + " " + pronunciation
           
  .click ->
    
    shown = $(this).data('shown') || false
    
    if shown
            
      $(this).powerTip('hide').data('shown', false)
      
    else          
      
      $(this).powerTip('show').data('shown', true)        
      
      sound_handler.play( index_tracker.current_point() )
      
      index_tracker.record_reminding()
  
  .mouseout ->
    
    $(this).powerTip('hide').data('shown', false)
  
  $('#wrong_answer_tooltip').powerTip
  
    trigger: 'manual'
        
  $('#provided_word_in_english')
  
  .keyup (event)-> check_correctness() if event.which == 13
  
  .focus -> $('#wrong_answer_tooltip').powerTip('hide')
  
  .focus()

  $('#next_point_btn').click -> check_correctness()
  
  $('#continue_learning_btn').on 'click', -> $('#learn_vocabulary_form, #turn_alert').toggle()  
    
  $('#stop_learning_btn').on 'click', ->
    
    $('#learning_canvas').hide()
    
    #$('#beloved').show()
       
    #getCompliment for_task: 'learn_vocabulary'
  
show_points_for_choosing = -> 
  
  valid_points = (point for point in points when point.point_type != 'prn')
    
  for point in valid_points
    
    $point = $('#sample_choosing_point').clone().attr('id', '').show()
    
    $('input', $point).data('id', point.id).prop('checked', false).attr('id', 'choosing_point_' + point.id)
    
    $('label', $point).html(point.content).attr('for', 'choosing_point_' + point.id)
    
    $('#choose_points').append($point)
    
  $('#sample_choosing_point').remove()
  
  valid_points
  
show_turn_finish_alert = (turn)->
  
  if turn == 3
    
    $('#turn_alert').removeClass('alert-info').addClass('alert-warning')
    
    $('#exceed_limit_warning').show()
    
    $('#continue_learning_btn').removeClass('btn-primary').addClass('btn-warning')
  
  if turn == 5
    
    $('#turn_alert').removeClass('alert-warning').addClass('alert-error')
    
    $('#continue_learning_btn').removeClass('btn-warning').addClass('btn-danger')
  
  $('#turn_indicator').html(turn)
    
  $('#learn_vocabulary_form, #turn_alert').toggle()

check_correctness = ->
  
  return $('#provided_word_in_english').fadeOut('fast').fadeIn('fast') if $.trim( $('#provided_word_in_english').val() ) == ''
  
  if index_tracker.current_point().content.toLowerCase() == $.trim( $('#provided_word_in_english').val().toLowerCase() ).replace(/\s+/g,' ')
    
    show_point index_tracker.next_point()
    
  else
    
    clearTimeout($('#wrong_answer_tooltip').data('timeout_id')) if $('#wrong_answer_tooltip').data('timeout_id')?
    
    $('#wrong_answer_tooltip').powerTip('show')
    
    $('#wrong_answer_tooltip').data 'timeout_id', setTimeout ->
      $('#wrong_answer_tooltip').powerTip('hide')
    , 2500
    
    index_tracker.record_reminding()
  
  $('#provided_word_in_english').val('')

show_point = (point) ->
  
  $('#image').empty()
  
  #if point.image.url?
    
  #  $('#image').append( $('<img/>').attr('src', point.image.url).css({position: 'absolute', top: '0', right: '0'}) )
    
  point_type = if point.point_type? then "<small><em>" + point.point_type + "</em></small>. " else ""
  
  $('#word_in_vietnamese').html(point_type + point.meaning)
  
  $('#point_number').html( index_tracker.current_index() + 1 + '/' + index_tracker.point_count() )

  
    