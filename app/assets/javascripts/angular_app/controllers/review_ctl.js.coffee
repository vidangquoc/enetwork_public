app.controller 'ReviewCtl', ['$scope', '$http', '$timeout', 'reviewTracker', 'soundHandler', 'invalidPointDetector', ($scope, $http, $timeout, reviewTracker, soundHandler, invalidPointDetector) ->
    
  $scope.spelling = ''
  
  learning_phases = ['spelling', 'grammar', 'speaking']
  
  reviewing_phases = ['spelling', 'speaking'] #listening
  
  mode = phases = around_levels = current_score = null;
  
  init_page = ->
    
    soundHandler.setup
    
      sound_path: '/sounds/(sound_id)/(version)'  
      
      swf_files_path: $scope.swf_files_path
      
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
    
    $scope.enable_window_keyup()

  finish_review =->
  
    return if no_points()
    
    $scope.review_active = false
    
    $scope.disable_window_keyup()
    
    $http.post( '/user_points/process_review', reminded_times: reviewTracker.reminded_times(), mode: mode )
    
    .then (response) =>
      
      response = response.data
      
      $scope.due_points = response.due_points
      
      $scope.total_points += response.learnt_points if response.learnt_points?
                  
      if response.due_points > 0
        
        init_review response.points
        
      else #no more points to review
        
        switch_to_learning_mode() if mode == 'reviewing'
        
        init_review response.new_points
      
      $scope.review_active = true
        
      process_result = response.process_review_result
      
      if process_result.level_changed != 0
        
        $scope.level_data.around_levels = response.around_levels
        
      if process_result.level_changed == 1 # user reaches new level
        
        $scope.new_level = response.around_levels[2]
        
        $scope.show_new_level()
      
      else if process_result.overcome_friends.length > 0 # user overcomes friends
        
        $scope.teaser_data = {action_id: process_result.action_id, friend_names: process_result.overcome_friends}
        
        $scope.show_teaser_updater()
        
      $scope.level_data.current_score = response.score
  
  $scope.show_teaser_updater = -> $scope.teaser_updater_shown = true
  
  $scope.show_new_level = -> $scope.new_level_shown = true
  
  #$scope.show_nav_bar = -> $rootScope.nav_bar_visible = true
  
  #$scope.hide_nav_bar = -> $rootScope.nav_bar_visible = false
  
  switch_to_learning_mode =->
    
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
    
    $scope.hide_nav_bar()
    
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
    
    clear_grammar_answer_statuses()  
    
    if ! $scope.chosen_answer_id?
      
      $("#current_point").effect('shake')
      
    else if right_answer_exist() && parseInt($scope.chosen_answer_id, 10) != current_point().question.right_answer_id
      
      find_answer($scope.chosen_answer_id).wrong_status = true
      $('input[id^=answer_]:checked').closest('li').effect('shake')
      
    else
      
      display_point reviewTracker.next_point()
  
  find_answer = (answer_id) ->
    
    (answer for answer in $scope.current_point.question.answers  when answer.id is parseInt(answer_id, 10))[0]
  
  clear_grammar_answer_statuses =->
    
    (answer for answer in $scope.current_point.question.answers  when answer.wrong_status is true)[0]?.wrong_status = false
    (answer for answer in $scope.current_point.question.answers  when answer.right_status is true)[0]?.right_status = false
  
  set_correct_grammar_answer =->
    
    clear_grammar_answer_statuses()
    
    $scope.chosen_answer_id = $scope.current_point.question.right_answer_id
    
    find_answer($scope.current_point.question.right_answer_id).right_status = true
    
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
  
  $scope.enable_window_keyup =-> $scope.window_keyup_enabled = true
    
  $scope.disable_window_keyup =-> $scope.window_keyup_enabled = false 
  
  $scope.remind_point =->
    
    if $scope.current_phase == 'spelling'
      
      reviewTracker.record_reminding()
      
      $scope.show_reminding = true
      
    else if $scope.current_phase == 'grammar'
      
      set_correct_grammar_answer()
      
      reviewTracker.record_reminding()
    
    play_sound() if $scope.current_phase != 'grammar'
    
  register_sounds =->
  
    return if no_points()
    
    soundHandler.register( reviewTracker.points )
  
  no_points =-> reviewTracker.points.length == 0
  
  display_point = (point) ->
    
    $scope.chosen_answer_id = null
    
    $scope.current_point = point
  
  #wrap init_page in $timeout to make sure that initial scope attributes are asigned before they are used
  $timeout -> init_page()
    
]