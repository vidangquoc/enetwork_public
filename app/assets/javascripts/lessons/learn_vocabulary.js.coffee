'use strict'

$ = jQuery 

$ ->
  
  window.index_tracker = new ReviewTracker(points, show_turn_finish_alert)
  
  show_point(index_tracker.current_point())
  
  $('#learn_vocabulary_form').submit (event)-> event.preventDefault()
  
  $('#remind_btn').tooltip
  
    trigger: 'click manual',
    
    title: ->
      
      current_point = index_tracker.current_point()
      
      if current_point.split_content? then current_point.split_content else current_point.content
      
  .click -> index_tracker.record_reminding()
  
  .mouseout -> $('#remind_btn').tooltip('hide')
  
  $('#provided_word_in_english').tooltip
  
    trigger: 'manual'
        
  .focus -> $('#provided_word_in_english').tooltip('hide')
  
  .keyup (event)-> check_correctness() if event.which == 13
  
  .focus()

  $('#next_point_btn').click -> check_correctness()
  
  
show_turn_finish_alert = (turn)->
  
  $('#turn_indicator').html(turn).closest('.alert').each ()->
    
    $(this).show().fadeOut('fast').fadeIn('fast')
    
    if turn == 3
      
      $(this).removeClass('alert-info').addClass('alert-warning')
      
      $('#exceed_limit_waring').show()
    
    $(this).removeClass('alert-warning').addClass('alert-error') if turn == 5

check_correctness = ->
  
  return $('#provided_word_in_english').fadeOut('fast').fadeIn('fast') if $.trim( $('#provided_word_in_english').val() ) == ''
  
  if index_tracker.current_point().content == $.trim( $('#provided_word_in_english').val() )
    
    show_point index_tracker.next_point()
    
  else
    
    clearTimeout($('#provided_word_in_english').data('timeout_id')) if $('#provided_word_in_english').data('timeout_id')?
    
    $('#provided_word_in_english').tooltip('show')
    
    $('#provided_word_in_english').data 'timeout_id', setTimeout ->
      $('#provided_word_in_english').tooltip('hide')
    , 3000
  
  $('#provided_word_in_english').val('')

show_point = (point) ->
  
  $('#word_in_vietnamese').html(point.meaning)
  
  $('#point_number').html( index_tracker.current_index() + 1 + '/' + index_tracker.point_count() )