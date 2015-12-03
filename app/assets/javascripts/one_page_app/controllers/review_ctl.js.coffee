app.controller 'ReviewCtl', ['$scope', '$http', '$timeout', 'reviewTracker', 'soundHandler', 'invalidPointDetector', ($scope, $http, $timeout, reviewTracker, soundHandler, invalidPointDetector) ->
  
  window.scope = $scope
  
  $scope.spelling = ''
  
  learning_phases = ['spelling', 'grammar', 'speaking']
  
  reviewing_phases = ['spelling', 'speaking'] #listening
  
  mode = phases = around_levels = current_score = null;
  
  #@teaser_updater = new TeaserUpdater()
  
  #@level_shower = new LevelShower()
  
  init_page = ->
    
    soundHandler.setup
    
      sound_path: $scope.sound_path  
      
      swf_files_path: $scope.swf_files_path
      
    #$('#remind_btn, #next_point').tooltip()
    
    $http.get('/user_points/init_review').then (response)->
      
      mode = response.data.mode
      
      phases = if mode == 'learning' then learning_phases else reviewing_phases

      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.due_points = response.data.due_points
      
      $scope.total_points = response.data.total_points
      
      $scope.current_phase = phases[0]
      
      init_review(response.data.points)
      
  init_review = (points) ->
    
    reviewTracker.reset(points, change_phase)
    
    register_sounds() 
    
    display_point current_point()
    
    $scope.review_active = true
    
    bind_window_keyup()

  finish_review =->
  
    return if no_points()
    
    $scope.review_active = false
    
    unbind_window_keyup()
    
    $http.post( $scope.process_review_path, reminded_times: reviewTracker.reminded_times(), mode: mode )
    
    .then (response) =>
      
      response = response.data
      
      $scope.due_points = response.due_points
      
      $scope.total_points += response.learnt_points if response.learnt_points?
                  
      if response.due_points > 0
        
        init_review response.points
        
      else #no more points to review
        
        change_mode() if mode == 'reviewing'
        
        init_review response.new_points
      
      $scope.review_active = true
        
      process_result = response.process_review_result
      
      if process_result.level_changed != 0
        
        $scope.level_data.around_levels = response.around_levels
        
      #if process_result.level_changed == 1 # user reaches new level
        
        #@level_shower.show(response.around_levels[2], @unbind_window_keyup, @bind_window_keyup)
      
      #else if process_result.overcome_friends.length > 0 # user overcomes friends
        
        #@teaser_updater.show(process_result.overcome_friends, process_result.action_id, @unbind_window_keyup, @bind_window_keyup)
      
      $scope.level_data.current_score = response.score
      
  change_mode =->
    
    mode = 'learning'
    
    phases = learning_phases
    
    $scope.current_phase = phases[0]
    
  $scope.move_on_to_next_point = ->
    
    $scope.show_reminding = false
    
    if $scope.current_phase == 'spelling'
      check_spelling()
    else if $scope.current_phase == 'grammar'
      check_grammar_answer()
    else if $scope.current_phase == 'speaking'
      play_sound()
      display_point reviewTracker.next_point()
    
    invalidPointDetector.detect current_point()
  
  check_spelling =->
    
    if spelling_empty() || spelling_correct() 
      
      play_sound()
      display_point reviewTracker.next_point()
      
    else
      
      $('#point_spelling').effect('shake')
      
    $scope.spelling = ''
  
  spelling_empty =->  $scope.spelling == ''
  
  spelling_correct =-> current_point().content.toLowerCase() == $scope.spelling.toLowerCase().replace(/\s+/g,' ')
  
  current_point =-> reviewTracker.current_point()
  
  check_grammar_answer  =->
    
    clear_grammar_error_state()  
    
    $chosen_radio = $('input[id^=answer_]:checked')
    
    if $chosen_radio.length == 0
      $("#current_point").effect('shake')
    else if right_answer_exist() && $chosen_radio.data('answer-id') != current_point().question.right_answer_id
      $chosen_radio.closest('li').css({backgroundColor: 'lightpink'}).effect('shake')
    else
      display_point reviewTracker.next_point()
  
  clear_grammar_error_state =->
    $('input[id^=answer_]').closest('li').css({backgroundColor: 'white'})
  
  set_correct_grammar_answer =->
    
    clear_grammar_error_state()
    
    $right_answer_radio = $('input[id=answer_' + current_point().question.right_answer_id + ']')
    $right_answer_radio.prop('checked', true)
    $right_answer_radio.closest('li').css({backgroundColor: 'lightgreen'})
    
  right_answer_exist =->
    if $('input[id=answer_' + current_point().question.right_answer_id + ']').length == 1
      true
    else
      Enetwork.send_error_message("No right answer exist for point #" + current_point().id)
      false
  
  play_sound =-> soundHandler.play( current_point(), $scope.current_phase != 'spelling' )
  
  change_phase =->
    
    $scope.current_phase = next_phase()
    
    if is_current_phase_first_phase()
      
      finish_review() 
    
  next_phase =-> if phases[phases.indexOf($scope.current_phase) + 1]? then phases[phases.indexOf($scope.current_phase) + 1] else phases[0]
  
  is_current_phase_first_phase =-> $scope.current_phase == phases[0]
  
  bind_window_keyup =->
    
    unbind_window_keyup() #prevent duplicate binding
    
    $(window).on 'keyup.enetwork', (event) ->
      
      if event.which == 38  #arrow up
        $('#remind_btn').click()       
      else if event.which == 39 ||  event.which == 13 #arrow right or Enter
        $("#next_point").click()
        
  unbind_window_keyup =-> $(window).off('keyup.enetwork')   
  
  $scope.remind_point =->
    
    if $scope.current_phase == 'spelling'
      reviewTracker.record_reminding()
    else if $scope.current_phase == 'grammar'
      set_correct_grammar_answer()
      reviewTracker.record_reminding()
    
    $scope.show_reminding = true
    
    play_sound() if $scope.current_phase != 'grammar'
  
  register_sounds =->
  
    return if no_points()
    
    soundHandler.register( reviewTracker.points )
  
  no_points =-> reviewTracker.points.length == 0
  
  display_point = (point) ->
    
    $scope.current_point = point
        
    $timeout ->
      $("#current_point input[type=radio]").off('keyup keydown keypress').on 'keyup keydown keypress', (event) -> event.preventDefault()
  
  $timeout -> init_page()
    
]