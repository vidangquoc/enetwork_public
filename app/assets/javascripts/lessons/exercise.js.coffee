#= require user_points/review/review_tracker
#= require shared/beloved

'use strict'

$ = jQuery 

$ ->
  
  $('#next_btn').on 'click', -> move_question(+1)
  
  $('#previous_btn').on 'click', -> move_question(-1)  
    
  $('.answer_explanation').popover trigger: 'hover click'
  
  $('#finish_exercise_btn').on 'click', ->
    
    $('#exercise,#beloved').toggle()
    
    $('#view_exercise_result_btn').show()
  
    getCompliment(for_task: 'do_exercise', for_correctness_percentage: Math.round(correct_number_of_answers()*100/questions.length))
    
  $('#view_exercise_result_btn').on 'click', ->
    
    show_result()
    
    $('#exercise,#beloved').toggle() 
   
  initialize_exercise()
      
initialize_exercise = ->
  
  $('#question_number').html( '1/' + number_of_questions )
  
  $('.question:first').show()
  
  $('body').data('question_index', 0)
  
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
      
      
show_result = ->
  
  $('.question').hide()
      
  for question in questions
        
    if !has_right_answer(question)
      
      $('#question_' + question.id).show()
      $('label[for=answer_' + question.right_answer_id + ']').css({color: 'green'})
      $('label[for=answer_' + chosen_answer_id + ']').css({color:'red', textDecoration: 'line-through'}) if chosen_answer_id?
  
  if correct_number_of_answers() == questions.length
    $('#result_notice_100_percent').show();
  else
    $('#result_notice').show()
    
  $('#number_of_correct_answers').html(correct_number_of_answers() + '/' + questions.length)
  $('input[name^=chosen_answer_id_for_question]').prop('disabled', true)
  $('#retake_btn').show()
  $('#control_buttons').hide()
  $('.answer_explanation, .to_grammar_point').show()
  
correct_number_of_answers = ->
  
  correct_number = 0
    
  correct_number += 1 for question in questions when has_right_answer(question)
  
  correct_number
  
has_right_answer = (question)->

  chosen_answer_id = $('input[name=chosen_answer_id_for_question_' + question.id + ']:checked').val()
  
  chosen_answer_id? && parseInt(chosen_answer_id) == question.right_answer_id