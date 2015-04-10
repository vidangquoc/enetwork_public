'use strict'

$ = jQuery 

$ ->
  
  $('body').data('exercise_content', $('#exercise').html() )  
   
  prepare_exercise()
    
  
prepare_exercise = ->
  
  $('#exercise').html( $('body').data('exercise_content' ) )
  
  $('#question_number').html( '1/' + number_of_questions )
  
  $('.question:first').show()
  
  $('body').data('question_index', 0)
  
  $('.answer_explanation').popover trigger: 'hover click'
  
  $('#next_btn').click -> move_question(+1)
  
  $('#previous_btn').click -> move_question(-1)
  
  $('#finish_exercise_btn').click -> prepare_exercise_result()
  
  $('#retake_btn').click -> prepare_exercise()
  
  
move_question = (direction) ->  
  
  index = $('body').data('question_index') + direction
  
  if index >= 0 && $('.question').get(index)?
    
    $('.question').hide()
       
    $( $('.question').get(index) ).show()
      
    $('body').data('question_index', index )
    
    $('#question_number').html( (index+1) + '/' + number_of_questions )    
    
  if index == number_of_questions - 1
    
     $('#next_btn').hide(); $('#finish_exercise_btn').show()
                              
  else
    
    $('#next_btn').show(); $('#finish_exercise_btn').hide()
      
      
prepare_exercise_result = ->
  
  $('.question').hide()
    
  correct_number_of_answers = 0
  
  for question in questions
    
    chosen_answer_id = $('input[name=chosen_answer_id_for_question_' + question.id + ']:checked').val()
       
    if chosen_answer_id? && parseInt(chosen_answer_id) == question.right_answer_id
      
      correct_number_of_answers += 1
      
    else
      
      $('#question_' + question.id).show()
      $('label[for=answer_' + question.right_answer_id + ']').css({color: 'green'})
      $('label[for=answer_' + chosen_answer_id + ']').css({color:'red', textDecoration: 'line-through'}) if chosen_answer_id?
  
  if correct_number_of_answers == questions.length
    $('#result_notice_100_percent').show();
  else
    $('#result_notice').show()
    
  $('#number_of_correct_answers').html(correct_number_of_answers + '/' + questions.length)
  $('input[name^=chosen_answer_id_for_question]').prop('disabled', true)
  $('#retake_exercise_buttons').show()
  $('#control_buttons').hide()
  $('.answer_explanation, .to_grammar_point').show()
  
  getCompliment(for_task: 'do_exercise', for_correctness_percentage: Math.round(correct_number_of_answers*100/questions.length))
  showBeloved()
  $('#view_exercise_result_btn').show()
  