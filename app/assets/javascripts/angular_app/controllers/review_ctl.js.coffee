app.controller 'ReviewCtl', ['$scope','$injector', ($scope, $injector) ->
    
  $http           = $injector.get('$http')
  $timeout        = $injector.get('$timeout')
  $filter         = $injector.get('$filter')
  $rootScope      = $injector.get('$rootScope')
  reviewTracker   = $injector.get('reviewTracker')
  soundHandler    = $injector.get('soundHandler')
  serverLogger    = $injector.get('serverLogger')
  deviceDetector  = $injector.get('deviceDetector')
  localStorageService   = $injector.get('localStorageService')
  invalidPointDetector  = $injector.get('invalidPointDetector')

  localStorageService.clearAll()
  
  $scope.spelling = ''
  
  local_storage_supported = $rootScope.local_storage_supported = localStorageService.isSupported
  
  serverLogger.log("Local Storage is not supported") if ! local_storage_supported
  
  learning_phases = ['spelling', 'grammar', 'speaking']
  
  reviewing_phases = ['spelling', 'speaking'] #listening
  
  mode = phases = around_levels = current_score = null;
  
  init_page = ->
    
    soundHandler.setup
    
      sound_path: '/sounds/(sound_id)/(version)'  
      
      swf_files_path: $scope.swf_files_path
    
    if review_data_available_in_local_storage()
        
      restore_review_data_from_local_storage()
            
    else
      
      load_review_data_from_server()
        
  load_review_data_from_server = ->
    
    $http.get('/user_points/init_review').then (response)->
        
      mode = response.data.mode
      
      phases = if mode == 'learning' then learning_phases else reviewing_phases

      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.due_points = response.data.due_points
      
      $scope.total_points = response.data.total_points
      
      $scope.current_phase = phases[0]
      
      init_review({points: response.data.points})
      
  init_review = (data, display_current_point = true) ->
    
    reviewTracker.reset(data, change_phase)
    
    register_sounds()
          
    $scope.review_active = true
    
    $scope.enable_window_keyup()
    
    display_point current_point() if display_current_point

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
        
        init_review(points: response.points)
        
      else #no more points to review
        
        switch_to_learning_mode() if mode == 'reviewing'
        
        init_review(points: response.new_points)
      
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
    
    store_review_data_to_local_storage()
    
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
      serverLogger.log("No right answer exist for point #" + current_point().id)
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
    
    store_review_data_to_local_storage()
    
  register_sounds =->
  
    return if no_points()
    
    soundHandler.register( reviewTracker.points )
  
  no_points =-> reviewTracker.points.length == 0
  
  display_point = (point) ->
    
    $scope.chosen_answer_id = null
    
    $scope.current_point = point
  
  store_review_data_to_local_storage = ->
    
    if local_storage_supported
      
      localStorageService.set('review_data_valid_date', format_date new Date() )
      
      localStorageService.set('mode', mode)
        
      localStorageService.set('phases', phases)
      
      localStorageService.set('level_data', $scope.level_data)
  
      localStorageService.set('due_points', $scope.due_points)
      
      localStorageService.set('total_points', $scope.total_points)
      
      localStorageService.set('current_phase', $scope.current_phase)
      
      localStorageService.set('current_point', $scope.current_point)
      
      localStorageService.set('chosen_answer_id', $scope.chosen_answer_id)
      
      localStorageService.set('show_reminding', $scope.show_reminding)
      
      localStorageService.set('review_data', reviewTracker.data())
    
  restore_review_data_from_local_storage = ->  
    
    if local_storage_supported
    
      mode = localStorageService.get('mode')
        
      phases = localStorageService.get('phases')
      
      $scope.level_data = localStorageService.get('level_data')
  
      $scope.due_points = localStorageService.get('due_points')
      
      $scope.total_points = localStorageService.get('total_points')
      
      $scope.current_phase = localStorageService.get('current_phase')
      
      $scope.current_point = localStorageService.get('current_point')
      
      $scope.chosen_answer_id = localStorageService.get('chosen_answer_id')
      
      $scope.show_reminding = localStorageService.get('show_reminding')
      
      init_review(localStorageService.get('review_data'), false)
    
  review_data_available_in_local_storage = ->
    
    valid_date = localStorageService.get('review_data_valid_date')
    
    local_storage_supported && valid_date? && valid_date == format_date( new Date() )
    
  format_date = (date)-> $filter('date')(date, 'MM/dd/yyyy')
    
  #wrap init_page in $timeout to make sure that initial scope attributes are asigned before they are used
  $timeout -> init_page()
    
]