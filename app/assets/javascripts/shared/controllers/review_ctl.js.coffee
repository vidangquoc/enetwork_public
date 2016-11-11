app.controller 'ReviewCtrl', ['$scope','$injector', ($scope, $injector) ->
  
  $timeout        = $injector.get('$timeout')
  $filter         = $injector.get('$filter')
  $state          = $injector.get('$state')
  $stateParams    = $injector.get('$stateParams')
  reviewTracker   = $injector.get('reviewTracker')
  soundHandler    = $injector.get('soundHandler')
  serverLogger    = $injector.get('serverLogger')
  httpApi         = $injector.get('httpApi')
  Constants       = $injector.get('Constants')
  platform        = $injector.get('platform')
  invalidPointDetector  = $injector.get('invalidPointDetector')
  reviewDataStorer      = $injector.get('reviewDataStorer')
  #reviewInactivityDetector = $injector.get('reviewInactivityDetector')
  reviewedSkillBuilder = $injector.get('reviewedSkillBuilder')
  exampleAlternativeParser = $injector.get('exampleAlternativeParser')
  
  previewing_lesson = $stateParams.lesson_id?
  
  $scope.review = {}
    
  $scope.states = {}
  
  $scope.states.spelling = '' 
    
  $scope.states.mode  = null

  $scope.review_active = false;
  
  init_page = ->
  
    soundHandler.setup
    
      sound_path: Constants.api_endpoint + 'sounds/(sound_id)/(version)'
          
    if review_data_available_in_local_storage() && !$stateParams.reload?
      
      restore_review_data()
            
    else
      
      if previewing_lesson
        load_points_of_lesson_for_previewing()
      else
        load_review_data_from_server()
    
    set_up_watches_and_subscribers()
    
    httpApi.get('points/types').then (response) -> $scope.point_types = response.data
      
  set_up_watches_and_subscribers = ->
    
    $scope.$watch "states", ->
      
      if $scope.review_active
        store_review_data()
    , true
    
    #reviewInactivityDetector.start(detect_if_reviewing_points_are_submited_somewhere_else)
    
    #$scope.$watch "states",( -> reviewInactivityDetector.track_last_activitiy() ), true
    
    #$scope.$on('$destroy', -> reviewInactivityDetector.stop())
        
  load_review_data_from_server = ->
    
    httpApi.get('/reviews/init_review').then (response)->
        
      $scope.states.mode = response.data.mode
      
      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.due_points = response.data.due_points
      
      $scope.total_points = response.data.total_points
      
      $scope.states.show_reminding = false
              
      init_review({points: response.data.points})
      
  load_points_of_lesson_for_previewing = ->
    
    url = "/reviews/load_points_of_lesson_for_previewing?lesson_id=" + $stateParams.lesson_id
    
    httpApi.get(url).then (response)->
      
      $scope.states.mode = response.data.mode
      
      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.due_points = response.data.due_points
      
      $scope.total_points = response.data.total_points
      
      $scope.states.show_reminding = false
              
      init_review({points: response.data.points})
      
  init_review = (data, points_restored = false) ->
    
    register_sounds(data.points)
    
    if previewing_lesson
      
      data.points = reviewedSkillBuilder.build_for_lesson_preview(data.points, $stateParams.skills)
      
    else
     
      data.points = reviewedSkillBuilder.build(data.points, $scope.states.mode)
    
    reviewTracker.reset(data, change_phase)
            
    $scope.review_active = true
    
    $scope.enable_window_keyup()
    
    $scope.current_point = null
    
    $scope.review.number_of_points = reviewTracker.point_count()
    
    if ! points_restored
      
      $scope.states.mastered_skills = {}
      
      $scope.review.phase_ended = false
      
      display_point reviewTracker.current_point()
  
  prepare_reminded_times = ->

    reminded_times = reviewTracker.reminded_times()
    
    for item in reminded_times
      
      is_mastered = false
      
      for mastered_skill of $scope.states.mastered_skills
        
        point_id_and_skill = mastered_skill.split(':')
        
        if item.point_id == parseInt(point_id_and_skill[0]) && item.skill_symbol == point_id_and_skill[1]
          
          is_mastered = true
          
      item.is_mastered = is_mastered
     
  finish_review =->
    
    return if no_points()
    
    $scope.review_active = false
    
    $scope.disable_window_keyup()
    
    httpApi.post( '/reviews/process_review', reminded_times: prepare_reminded_times(), mode: $scope.states.mode )
    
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
  
  $scope.track_action_data = ->
    
    return {} if !$scope.current_point
    
    {
      skill: $scope.current_point.reviewed_skill,
      point_id: $scope.current_point.id
    }
  
  $scope.refresh = -> #this is only available on mobile
    
    $scope.$broadcast('scroll.refreshComplete')
    
    $scope.review_active = false;
    
    load_review_data_from_server()
  
  switch_to_learning_mode =-> $scope.states.mode = 'learning'
  
  switch_to_reviewing_early_mode =-> $scope.states.mode = 'reviewing_early'
    
  $scope.next_point = (is_right = true)->
    
    return if check_first_listening()
    
    $scope.states.show_reminding = false
    $scope.states.recorded = null
    
    if $scope.states.current_stage == 'asking'
      
      if $scope.current_point.reviewed_skill == 'interpret'
        play_sound() 
      else if $scope.current_point.reviewed_skill == 'pronounce'
        play_sound()
      else if $scope.current_point.reviewed_skill == 'grammar'
        play_sound()
        if($scope.current_point.question.question_type == 'choosing')
          set_correct_grammar_answer_of_choosing_type()
        else
          set_correct_grammar_answer_of_filling_in_type()
      
      if !$scope.states.reminded
        $scope.states.current_stage = 'reminding'
        return
        
    if !is_right
      reviewTracker.record_reminding()
    
    if $scope.current_point.reviewed_skill == 'spelling'
      check_spelling()
    else if $scope.current_point.reviewed_skill == 'interpret'
      display_point reviewTracker.next_point()
    else if $scope.current_point.reviewed_skill == 'pronounce'
      display_point reviewTracker.next_point()
    else if $scope.current_point.reviewed_skill == 'grammar'
      display_point reviewTracker.next_point()
    #else if $scope.current_point.reviewed_skill == 'pronouncing'
    #  play_sound()
    #  display_point reviewTracker.next_point()
    #else if $scope.current_point.reviewed_skill == 'grammar'
    #  if($scope.current_point.question.question_type == 'choosing')
    #    check_grammar_answer_of_choosing_type()
    #  else
    #    check_grammar_answer_of_filling_in_type()
    #else if $scope.current_point.reviewed_skill == 'translating'
    #  check_translating()
    #else if $scope.current_point.reviewed_skill == 'speaking'
    #  play_sound()
    #  display_point reviewTracker.next_point()
    #else if $scope.current_point.reviewed_skill == 'listening' || $scope.current_point.reviewed_skill == 'dictating'
    #  display_point reviewTracker.next_point()
    
    invalidPointDetector.detect $scope.current_point
    
  next_point_without_checking = ->
    
    display_point reviewTracker.next_point()
      
  $scope.previous_point = ->
    
    $scope.review.phase_ended = false
    
    display_point reviewTracker.previous_point()
    
  $scope.remind_point =->
    
    return if check_first_listening()
    
    $scope.states.show_reminding = true
    
    $scope.states.example_alternatives = parse_example_alternatives()
      
    if $scope.current_point.reviewed_skill == 'grammar'
      
      if($scope.current_point.question.question_type == 'choosing')
      
        set_correct_grammar_answer_of_choosing_type()
        
      else
        
        set_correct_grammar_answer_of_filling_in_type()
      
    reviewTracker.record_reminding()
    
    $scope.states.reminded = true
    
    if ['interpret', 'pronounce', 'sentence_dictate', 'sentence_reverse_dictate'].indexOf($scope.current_point.reviewed_skill) != -1
    
      play_sound() 
  
  $scope.mark_as_mastered = ->
    
    $scope.states.mastered_skills[$scope.current_point.id + ":" + $scope.current_point.reviewed_skill] = true
    
    reviewTracker.clear_reminding()
    
    next_point_without_checking()
  
  $scope.mark_as_unmastered = ->
    
    delete $scope.states.mastered_skills[$scope.current_point.id + ":" + $scope.current_point.reviewed_skill]
        
  check_first_listening = ->
    
    if $scope.states.first_listening
      
      $scope.play_sound_for_first_listening()
      
      return true
    
    else
      
      false  
  
  check_spelling =->
    
    if spelling_correct() 
      
      play_sound()
      display_point reviewTracker.next_point()
      $scope.states.spelling = ''
      
    else
      
      shake_review_pane()
  
  check_translating = ->
    
    if translating_correct() 
      
      display_point reviewTracker.next_point()
      $scope.states.spelling = ''
      
    else
      
      shake_review_pane()
  
  spelling_correct =-> $scope.current_point.content.toLowerCase() == $scope.states.spelling.toLowerCase().replace(/\s+/g,' ')
  
  translating_correct =->
    
    correct_sentences = parse_example_alternatives()
    
    correct = false
    
    strip_input = strip_periods($scope.states.spelling || '')
    
    for sentence in correct_sentences
    
      strip_sentence = strip_periods(sentence)
    
      if strip_input == strip_sentence
        
        correct = true
        
        break
    
    correct    
  
  parse_example_alternatives = ->
    
    alternatives = []
    
    if $scope.current_point.main_example?
    
      alternatives = [$scope.current_point.main_example.content]
        
      for alternative in $scope.current_point.main_example.alternatives
        
        for parsed_alternative in exampleAlternativeParser.parse(alternative.content)
          
          alternatives.push(parsed_alternative)
    
    alternatives
  
  strip_periods = (content)->
    
    content.replace(/[.,?!:;'"]+/g, '').toLowerCase().replace(/\s+/g,' ').replace(/\s+$/, '').replace(/^\s+/, '')
  
  check_grammar_answer_of_choosing_type  =->
    
    clear_grammar_answer_statuses_of_choosing_type()  
    
    if ! $scope.states.chosen_answer_id?
      
      shake_review_pane()
      
    else if right_answer_of_choosing_type_exist() && parseInt($scope.states.chosen_answer_id, 10) != $scope.current_point.question.right_answer_id
      
      $scope.states.answer_with_wrong_status_id = $scope.states.chosen_answer_id 
      shake_review_pane()
      
    else
      
      display_point reviewTracker.next_point()
  
  check_grammar_answer_of_filling_in_type = ->
    
    answer = if $scope.states.answer? then $scope.states.answer else ''
    
    if(answer.toLowerCase() == $scope.current_point.question.answer.toLowerCase())
      $scope.states.answer = ''
      display_point reviewTracker.next_point()
    else
      shake_review_pane()
  
  clear_grammar_answer_statuses_of_choosing_type =->
    
    $scope.states.answer_with_wrong_status_id = null
    $scope.states.answer_with_right_status_id = null
  
  set_correct_grammar_answer_of_choosing_type =->
    
    clear_grammar_answer_statuses_of_choosing_type()
    
    $scope.states.chosen_answer_id = $scope.current_point.question.right_answer_id
    
    $scope.states.answer_with_right_status_id = $scope.current_point.question.right_answer_id
    
  set_correct_grammar_answer_of_filling_in_type =->
    
    $scope.states.answer = $scope.current_point.question.answer
    
  right_answer_of_choosing_type_exist =->
    
    right_answer = (answer for answer in $scope.current_point.question.answers  when answer.id is $scope.current_point.question.right_answer_id)[0]
    
    if right_answer?
      true
    else
      serverLogger.log("No right answer exist for point #" + $scope.current_point.id)
      false
      
  shake_review_pane = ->
    
    $scope.review.shake_pane = true
    
    focus_input()
    
  play_sound =->
    
    if $scope.current_point.reviewed_skill != 'interpret' && $scope.current_point.reviewed_skill != 'pronounce'
      soundHandler.play_sound($scope.current_point.main_example.sound) if $scope.current_point.main_example?.sound?.has_data
    else
      soundHandler.play_sound($scope.current_point.sound) if $scope.current_point.sound?.has_data
      
  $scope.play_sound_for_first_listening = ->
    
    play_sound();
    
    $scope.states.first_listening = false;
      
  $scope.play_sound = play_sound
  
  change_phase =->
    
    $scope.review.phase_ended = true
    
    finish_review() if !previewing_lesson
    
  $scope.enable_window_keyup =-> $scope.window_keyup_enabled = true
    
  $scope.disable_window_keyup =-> $scope.window_keyup_enabled = false 
  
  register_sounds = (points)->
    
    soundHandler.release_all_sounds()
    
    for point in points
        
      soundHandler.register_sound(point.sound) if point.sound?.has_data
      
      soundHandler.register_sound(point.main_example.sound) if point.main_example?.sound?.has_data
        
  no_points =-> reviewTracker.points.length == 0
  
  display_point = (point) ->
    
    return if $scope.review.phase_ended
    
    $scope.states.first_listening = ($scope.current_point?.reviewed_skill != 'listening' && point.reviewed_skill == 'listening')
    
    reset_states()
    
    $scope.states.current_point_id = point.id

    #focus_input()
    
    $scope.current_point = point
    
    $scope.review.current_index = reviewTracker.index_of_current_point()
    
    play_sound() if $scope.current_point.reviewed_skill == 'listening' && !$scope.states.first_listening
    
  #focus_input = ->
    
  #  $scope.states.focus_input = Math.random()
  
  reset_states = ->
    
    $scope.states.chosen_answer_id = null
    
    $scope.states.current_stage = 'asking'
    
    $scope.states.reminded = false
  
    $scope.states.show_reminding = false
    
    $scope.states.recorded = null
    
    $scope.states.spelling = ''
    
    $scope.states.answer = ''
  
  store_review_data = ->
    
    reviewDataStorer.store($scope.states, reviewTracker.data())
    
  restore_review_data = ->  
    
    stored_data = reviewDataStorer.restore()
    
    skills = (skill for skill in stored_data.review_data.skills when skill[1] != 'dictating')
    
    httpApi.post('/reviews/load_points_being_reivewed', mode: stored_data.states.mode, skills: skills).then (response)->
      
      $scope.states = stored_data.states
            
      $scope.level_data = {around_levels: response.data.around_levels, current_score: response.data.score}
      
      $scope.total_points = response.data.total_points
      
      $scope.due_points = response.data.due_points
      
      stored_data.review_data.points = response.data.points
      
      init_review(stored_data.review_data, true)
      
      $scope.current_point = reviewTracker.current_point()
      
      $scope.review.current_index = reviewTracker.index_of_current_point()
      
    , (response) ->
      
      load_review_data_from_server()
      
  review_data_available_in_local_storage = -> return reviewDataStorer.review_data_available()
  
  #detect_if_reviewing_points_are_submited_somewhere_else = ->
  #  
  #  httpApi.post('/reviews/today_reviewed_skills_exist', point_ids: reviewTracker.data().point_ids).then (response) ->
  #    
  #    if response.data.exist
  #    
  #      reviewDataStorer.clear()
  #      
  #      $scope.logout()
        
  #wrap init_page in $timeout to make sure that initial scope attributes are asigned before they are used
  $timeout -> init_page()
    
]