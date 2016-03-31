app.controller 'ReviewCtrl', ['$scope','$injector', ($scope, $injector) ->
  
  $timeout        = $injector.get('$timeout')
  $filter         = $injector.get('$filter')
  $state          = $injector.get('$state')
  reviewTracker   = $injector.get('reviewTracker')
  soundHandler    = $injector.get('soundHandler')
  serverLogger    = $injector.get('serverLogger')
  httpApi         = $injector.get('httpApi')
  Auth            = $injector.get('Auth')
  Constants       = $injector.get('Constants')
  platform        = $injector.get('platform')
  invalidPointDetector  = $injector.get('invalidPointDetector')
  reviewDataStorer      = $injector.get('reviewDataStorer')
  #reviewInactivityDetector = $injector.get('reviewInactivityDetector')
  
  phases = {
    reviewing: ['spelling', 'translating', 'speaking'], #listening
    reviewing_early: ['spelling', 'translating', 'speaking'],
    learning: ['spelling', 'grammar', 'speaking'],
  }
  
  init_page = ->
    
    $scope.review = {}
    
    $scope.states = {}
  
    $scope.states.spelling = ''
    
    $scope.states.mode = $scope.phases = null;
  
    $scope.review_active = false;
  
    soundHandler.setup
    
      sound_path: Constants.api_endpoint + 'sounds/(sound_id)/(version)'  
      
    if review_data_available_in_local_storage()
        
      restore_review_data()
            
    else
      
      load_review_data_from_server()
    
    set_up_watches_and_subscribers()  
      
  set_up_watches_and_subscribers = ->
    
    $scope.$watch "states", ->
      if $scope.review_active
        store_review_data()
    , true
    
    #reviewInactivityDetector.start(detect_if_reviewing_points_are_submited_somewhere_else)
    
    #$scope.$watch "states",( -> reviewInactivityDetector.track_last_activitiy() ), true
    
    #$scope.$on('$destroy', -> reviewInactivityDetector.stop())
        
  load_review_data_from_server = ->
    
    httpApi.get('/user_points/init_review').then (response)->
        
      $scope.states.mode = response.data.mode
      
      $scope.phases = phases[$scope.states.mode]

      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.due_points = response.data.due_points
      
      $scope.total_points = response.data.total_points
      
      $scope.states.current_phase = $scope.phases[0]
      
      $scope.states.show_reminding = false
      
      init_review({points: response.data.points})
      
  init_review = (data, show_current_point = true) ->
    
    reviewTracker.reset(data, change_phase)
    
    register_sounds()
          
    $scope.review_active = true
    
    $scope.enable_window_keyup()
    
    display_point current_point() if show_current_point
    
  finish_review =->
  
    return if no_points()
    
    $scope.review_active = false
    
    $scope.disable_window_keyup()
    
    httpApi.post( '/user_points/process_review', reminded_times: reviewTracker.reminded_times(), mode: $scope.states.mode )
    
    .then (response) =>
      
      response = response.data
      
      $scope.due_points = response.due_points
      
      $scope.total_points += response.learnt_points if response.learnt_points?
                  
      if response.due_points > 0
        
        init_review(points: response.points)
        
      else #no more points to review
        
        if response.new_points.length > 0
        
          switch_to_learning_mode() if $scope.states.mode == 'reviewing'
          
          init_review(points: response.new_points)
        
        else
          
          switch_to_reviewing_early_mode() if $scope.states.mode == 'learning'
          
          init_review(points: response.points)
          
      
      $scope.review_active = true
        
      process_result = response.process_review_result
      
      if process_result.level_changed != 0
        
        $scope.level_data.around_levels = response.around_levels
        
      if process_result.level_changed == 1 # user reaches new level
        
        $scope.new_level = response.around_levels[1]
        
        $scope.show_new_level()
      
      else if process_result.overcome_friends.length > 0 # user overcomes friends
        
        $scope.teaser_data = {action_id: process_result.action_id, friend_names: process_result.overcome_friends}
        
        $scope.show_teaser_updater()
        
      $scope.level_data.current_score = response.score
  
  $scope.show_teaser_updater = -> $scope.review.teaser_updater_shown = true
  
  $scope.show_new_level = -> $scope.review.new_level_shown = true
  
  $scope.refresh = -> #this is only available on mobile
    
    $scope.$broadcast('scroll.refreshComplete')
    
    $scope.review_active = false;
    
    load_review_data_from_server()
  
  switch_to_learning_mode =->
    
    $scope.states.mode = 'learning'
    
    $scope.phases = phases[$scope.states.mode]
    
    $scope.states.current_phase = $scope.phases[0]
  
  switch_to_reviewing_early_mode =->
    
    $scope.states.mode = 'reviewing_early'
    
    $scope.phases = phases[$scope.states.mode]
    
    $scope.states.current_phase = $scope.phases[0]
    
  $scope.move_on_to_next_point = ->
    
    $scope.states.show_reminding = false
    
    if $scope.states.current_phase == 'spelling'
      check_spelling()
    else if $scope.states.current_phase == 'grammar'
      check_grammar_answer()
    else if $scope.states.current_phase == 'translating'
      check_translating()
    else if $scope.states.current_phase == 'speaking'
      play_sound()
      display_point reviewTracker.next_point()
    
    invalidPointDetector.detect current_point()
    
  check_spelling =->
    
    if spelling_empty() || spelling_correct() 
      
      play_sound()
      display_point reviewTracker.next_point()
      $scope.states.spelling = ''
      
    else
      
      shake_review_pane()
  
  check_translating = ->
    
    if spelling_empty() || translating_correct() 
      
      display_point reviewTracker.next_point()
      $scope.states.spelling = ''
      
    else
      
      shake_review_pane()
  
  spelling_empty =->  $scope.states.spelling == ''
  
  spelling_correct =-> current_point().content.toLowerCase() == $scope.states.spelling.toLowerCase().replace(/\s+/g,' ')
  
  translating_correct =-> current_point().main_example.content.toLowerCase() == $scope.states.spelling.toLowerCase().replace(/\s+/g,' ')
  
  current_point =-> reviewTracker.current_point()
  
  check_grammar_answer  =->
    
    clear_grammar_answer_statuses()  
    
    if ! $scope.states.chosen_answer_id?
      
      shake_review_pane()
      
    else if right_answer_exist() && parseInt($scope.states.chosen_answer_id, 10) != current_point().question.right_answer_id
      
      $scope.states.answer_with_wrong_status_id = $scope.states.chosen_answer_id 
      shake_review_pane()
      
    else
      
      display_point reviewTracker.next_point()
  
  clear_grammar_answer_statuses =->
    
    $scope.states.answer_with_wrong_status_id = null
    $scope.states.answer_with_right_status_id = null
  
  set_correct_grammar_answer =->
    
    clear_grammar_answer_statuses()
    
    $scope.states.chosen_answer_id = $scope.current_point.question.right_answer_id
    
    $scope.states.answer_with_right_status_id = $scope.current_point.question.right_answer_id
    
  right_answer_exist =->
    
    right_answer = (answer for answer in $scope.current_point.question.answers  when answer.id is $scope.current_point.question.right_answer_id)[0]
    
    if right_answer?
      true
    else
      serverLogger.log("No right answer exist for point #" + $scope.current_point.id)
      false
      
  shake_review_pane = -> $scope.review.shake_pane = true
    
  play_sound =-> soundHandler.play( current_point(), $scope.states.current_phase != 'spelling' )
  
  change_phase =->
    
    $scope.states.current_phase = next_phase()
    
    if is_current_phase_first_phase()
      
      finish_review() 
    
  next_phase =-> if $scope.phases[$scope.phases.indexOf($scope.states.current_phase) + 1]? then $scope.phases[$scope.phases.indexOf($scope.states.current_phase) + 1] else $scope.phases[0]
  
  is_current_phase_first_phase =-> $scope.states.current_phase == $scope.phases[0]
  
  $scope.enable_window_keyup =-> $scope.window_keyup_enabled = true
    
  $scope.disable_window_keyup =-> $scope.window_keyup_enabled = false 
  
  $scope.remind_point =->
    
    if $scope.states.current_phase == 'spelling' || $scope.states.current_phase == 'speaking'
      
      $scope.states.show_reminding = true
      
    else if $scope.states.current_phase == 'grammar'
      
      set_correct_grammar_answer()
      
    else if $scope.states.current_phase == 'translating'
      
      $scope.states.show_reminding = true
      
      $scope.states.example_alternatives = [$scope.current_point.main_example.content]
    
    reviewTracker.record_reminding()
    
    play_sound() if $scope.states.current_phase != 'grammar' && $scope.states.current_phase != 'translating'
  
  register_sounds =->
  
    return if no_points()
    
    soundHandler.register( reviewTracker.points )
  
  no_points =-> reviewTracker.points.length == 0
  
  display_point = (point) ->
    
    $scope.states.chosen_answer_id = null
    
    $scope.states.current_point_id = point.id
    
    $scope.current_point = point
  
  store_review_data = -> reviewDataStorer.store($scope.states, reviewTracker.data())
    
  restore_review_data = ->  
    
    stored_data = reviewDataStorer.restore()
    
    stored_phases = phases[stored_data.states.mode]
    
    need_refresh = !stored_phases? || stored_phases.indexOf(stored_data.states.current_phase) == -1
    
    if ! need_refresh
      
      httpApi.post('/user_points/load_reviewing_points', point_ids: stored_data.review_data.point_ids)
      
      .then (response)->
        
        $scope.states = stored_data.states
    
        $scope.phases = phases[$scope.states.mode]
        
        $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
        
        $scope.total_points = response.data.total_points
        
        $scope.due_points = response.data.due_points
        
        stored_data.review_data.points = response.data.points
        
        init_review(stored_data.review_data, false)
        
        $scope.current_point = reviewTracker.current_point()
        
      , (response) ->
        
        load_review_data_from_server()
      
    else
      
      load_review_data_from_server()
      
  review_data_available_in_local_storage = -> reviewDataStorer.review_data_available()
  
  detect_if_reviewing_points_are_submited_somewhere_else = ->
    
    httpApi.post('/user_points/today_reviewed_points_exist', point_ids: reviewTracker.data().point_ids).then (response) ->
      
      if response.data.exist
      
        reviewDataStorer.clear()
        
        $scope.logout()
        
  #wrap init_page in $timeout to make sure that initial scope attributes are asigned before they are used
  $timeout -> init_page()
    
]