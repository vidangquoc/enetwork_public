#= require howler-1.1.7
#= require soundmanager2-jsmin
#= require ../user_points/review/sound_handler
#= require ../user_points/review/review_tracker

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
  
  #for exercise
  $('body').data('exercise_content', $('#exercise').html() )
  
  prepare_exercise()
  
  #for vocabulary learning
  window.index_tracker = new ReviewTracker(points)
  
  show_point(index_tracker.current_point())
  
  $('#learn_vocabulary_form').submit (event)-> event.preventDefault()
  
  $('#remind_btn').tooltip
    trigger: 'click manual',
    title: ->
      index_tracker.current_point().content
      
  .click -> index_tracker.record_reminding()
  
  .mouseout -> $('#remind_btn').tooltip('hide')
  
  $('#provided_word_in_english').tooltip
  
    trigger: 'manual'
        
  .focus -> $('#provided_word_in_english').tooltip('hide')
  
  .keyup (event)-> check_correctness() if event.which == 13
  
  .focus()

  $('#next_point_btn').click -> check_correctness()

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
  
prepare_exercise = ->
  
  $('#exercise').html( $('body').data('exercise_content' ) )
  
  $('#question_number').html( '1/' + number_of_questions )
  
  $('.question:first').show()
  
  $('body').data('question_index', 0)
  
  $('#next_btn').click -> move_question(+1)
  
  $('#previous_btn').click -> move_question(-1)
  
  $('#view_exercise_result_btn').click -> view_exercise_result()
  
  $('#retake_btn').click -> prepare_exercise()
  
  
move_question = (direction) ->  
  
  index = $('body').data('question_index') + direction
  
  if index >= 0 && $('.question').get(index)?
    
    $('.question').hide()
       
    $( $('.question').get(index) ).show()
      
    $('body').data('question_index', index )
    
    $('#question_number').html( (index+1) + '/' + number_of_questions )    
    
  if index == number_of_questions - 1
    
     $('#next_btn').hide(); $('#view_exercise_result_btn').show()
                              
  else
    
    $('#next_btn').show(); $('#view_exercise_result_btn').hide()
      
      
view_exercise_result = ->
  
  $('.question').hide()
   
  correct_number_of_answers = 0
  
  for question in questions
    
    chosen_answer_id = $('input[name=chosen_answer_id_for_question_' + question.id + ']:checked').val()
       
    if chosen_answer_id? && parseInt(chosen_answer_id) == question.right_answer_id
      
      correct_number_of_answers += 1
      
    else
      
      $('#question_' + question.id).show()
      $('#answer_' + question.right_answer_id + '_container').css({border: 'solid green 1px'})
      $('#answer_' + chosen_answer_id + '_container').css({border: 'solid red 1px'}) if chosen_answer_id?
  
  $('#result_notice').show()
  $('#number_of_correct_answers').html(correct_number_of_answers + '/' + questions.length)
  $('input[name^=chosen_answer_id_for_question]').prop('disabled', true)
  $('#retake_exercise_buttons').show()
  $('#control_buttons').hide()  
  
    
  
    
    
    