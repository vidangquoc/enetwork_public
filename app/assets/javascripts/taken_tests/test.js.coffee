#= require jquery.storageapi
#= require shared/beloved

'use strict'

$ = jQuery 

window.initialize_test = ->    
   
  $('#next_btn').click -> move_question(+1)
  
  $('#previous_btn').click -> move_question(-1)
  
  $('.answer').click (event) -> store_answers()
  
  restore_answers()
  
  #count_down('count_down', minutes, seconds, -> $('#test_submit').click() )
  
  $('#test_submit').on 'click', (event)->          
    
    $.ajax
      method: 'put'
      data: $(this).closest('form').serialize()
      success: (response) ->
        
        clear_stored_answers()
        
        $('#main_container .row').html(response)
        
        $('#main_container .row').find("script").each -> eval $(this).text()
        
        initializeBeloved()
        
move_question = (direction) ->
  
  index = get_question_index() + direction
  
  if index >= 0 && $('.question').get(index)?
    
    $('.question').hide()
       
    $( $('.question').get(index) ).show()
      
    set_question_index(index)
    
    $('#question_number').html( (index+1) + '/' + number_of_questions )
    
  store_answers()
    
count_down = (container_id, min, sec, timeout_action) ->

  sec--
  
  if (sec == -1)
    
    sec = 59;
    
    min = min - 1; 
     
  $('#' + container_id).html( ( if min<=9 then "0" + min else min ) + " : " + ( if sec<=9 then "0" + sec else sec ) )
  
  timeoutId = setTimeout( ->
    
    count_down(container_id, min, sec, timeout_action)
    
  , 1000)
  
  if ( (min == 0 && sec == 0) || min < 0 )
    
    clearTimeout(timeoutId)
    
    timeout_action()
  
store_answer = (question_id, answer_id) ->
   
  answers = get_stored_answers()
  
  answers[question_id] = answer_id  
  
  $.localStorage.set("lesson_test_answers", answers)
  
store_answers = ->
  
  answers = {}
  
  answers['question_index'] = get_question_index()
  
  $('.question').each ->
    
    question_id = $(this).data('id')
    
    chosen_anser_id = $('.answer:checked', $(this)).data('id')
    
    answers[question_id] = chosen_anser_id  
  
  $.localStorage.set("lesson_test_answers", answers)

get_stored_answers = -> $.localStorage.get("lesson_test_answers") || {}
  
clear_stored_answers = -> $.localStorage.set("lesson_test_answers", {})
  
restore_answers = ->
  
  stored_answers = get_stored_answers()
  
  console.log stored_answers;
    
  question_index = stored_answers['question_index'] || 0
  
  set_question_index(question_index)
  
  $('#question_number').html( (question_index + 1) + '/' + number_of_questions )
  
  $('.question:eq(' + question_index + ')').show()
   
  for question_id, answer_id of stored_answers
    
    $("#question_" + question_id + " input[data-id=" + answer_id + "]").prop('checked', true)
    
    $("#question_" + question_id + " input[data-id=" + answer_id + "]").css(border: 'solid red 1px')      
  
get_question_index = -> $('body').data('question_index') || 0

set_question_index = (index)-> $('body').data('question_index', index)
  
  
