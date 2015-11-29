'use strict'

$ = jQuery 

$ ->
   
  reviewer = new Reviewer(window.mode)
  reviewer.init_review(points)

class Reviewer
  
  review_tracker: null
  
  sound_handler: null
  
  teaser_updater: null
  
  level_shower: null
  
  mode: 'reviewing' # reviewing, learning
  
  learning_phases: ['spelling', 'grammar',  'speaking']
   
  reviewing_phases: ['spelling', 'speaking'] #listening
    
  current_phase: null

  constructor: (mode)->
    
    @mode = mode
    
    @phases = if mode == 'learning' then @learning_phases else @reviewing_phases
  
    @current_phase = @phases[0]
    
    @show_current_phase()
    
    @teaser_updater = new TeaserUpdater()
    
    @level_shower = new LevelShower()
    
    @sound_handler = new SoundHandler
    
      sound_path: sound_path  
      
      onregistering: (percent) => @update_sound_registering_percent(percent)
      
      onregistered: => @all_sound_registered()
                
    $('#next_point').on 'click',      => @move_on_to_next_point()
    
    $('#remind_btn').on 'click',      => @remind_point()
        
    $(window).on 'resize',            => @organize_ui()
    
    .on 'load',              => @organize_ui()
      
    $('#remind_btn, #next_point').tooltip()
  
  init_review: (points) ->
        
    @review_tracker = new ReviewTracker(points, => @change_phase() )
    
    @register_sounds() 
    
    @organize_ui()
          
    @display_point @current_point()
    
    @bind_window_keyup()
    
    $('#review_pane').css('display', 'inline-block')
    
    @display_level(around_levels, current_score)
    
  
  finish_review: =>
  
    return if @no_points()
    
    @start_finish_review()      
    
    $.postJSON( process_review_path, reminded_times: @review_tracker.reminded_times(), mode: @mode )
    
    .success (response) =>
                  
      $("#due_points").html(' ' + response.due_points)
      
      $("#total_points").html( parseInt($("#total_points").html()) + response.learnt_points ) if response.learnt_points?
      
      if response.due_points > 0
        
        @init_review response.points
        
        @stop_finish_review()
        
      else #no more points to review
        
        @change_mode() if @mode == 'reviewing'
        
        @init_review response.new_points
        
        @stop_finish_review()
      
      process_result = response.process_review_result
      
      if process_result.level_changed != 0
        
        window.around_levels = response.around_levels
        
      if process_result.level_changed == 1 # user reaches new level
        
        @level_shower.show(response.around_levels[2], @unbind_window_keyup, @bind_window_keyup)
      
      else if process_result.overcome_friends.length > 0 # user overcomes friends
        
        @teaser_updater.show(process_result.overcome_friends, process_result.action_id, @unbind_window_keyup, @bind_window_keyup)
      
      @display_level(window.around_levels, response.score)
      
                                        
  change_phase: ->
    
    @current_phase = @next_phase()
        
    if @is_current_phase_first_phase()
      @clear_display_screen()
      @finish_review()
    
    @show_current_phase()
    
  show_current_phase: ->
    
    $('.phase').hide()
    $('.' + @current_phase).show()
  
  next_phase: -> if @phases[@phases.indexOf(@current_phase) + 1]? then @phases[@phases.indexOf(@current_phase) + 1] else @phases[0]
  
  change_mode: ->
    
    @mode = 'learning'
    
    @phases = @learning_phases
    
    @current_phase = @phases[0]
    
    @show_current_phase()
  
  is_current_phase_first_phase: -> @current_phase == @phases[0]
  
  bind_window_keyup: ->
    
    $(window).on 'keyup.enetwork', (event) =>
      
      if event.which == 38  #arrow up
        $('#remind_btn').click()       
      else if event.which == 39 ||  event.which == 13 #arrow right or Enter
        $("#next_point").click()
        
  unbind_window_keyup: -> $(window).off('keyup.enetwork')   
    
  remind_point: ->
    
    if @current_phase == 'spelling'
      pronunciation = if @current_point().pronunciation then " /" + @current_point().pronunciation + "/" else ""      
      $('#reminded_content').html( @split_content(@current_point()) + pronunciation + @google_search_link()).show()
      @review_tracker.record_reminding()
    else if @current_phase == 'grammar'
      @set_correct_grammar_answer()
      @review_tracker.record_reminding()
    else
      $('#reminded_content').html( @current_point().main_example.content ).show()    
    
    @play_sound() if @current_phase != 'grammar'
  
  google_search_link: ->
    google_search_key = if @current_point().google_search_key then @current_point().google_search_key else @current_point().content
    link = "https://www.google.com/search?safe=active&tbm=isch&q=" + google_search_key
    " <a class='google_search_link' target='_blank' href='" +link+ "'>(Xem hình minh họa)</a>"
    
  split_content: (point)-> if point.split_content then point.split_content else point.content
  
  move_on_to_next_point: ->
    if @current_phase == 'spelling'
      @check_spelling()
    else if @current_phase == 'grammar'
      @check_grammar_answer()
    else
      @play_sound()
      @display_point @review_tracker.next_point()
    
    @detect_invalid_current_point()  
         
  check_spelling: ->
    
    if @spelling_empty() || @spelling_correct() 
      
      @play_sound()
      @display_point @review_tracker.next_point()
      
    else
      
      @show_incorrect_spelling_tip()
      
    $('#point_spelling').val('')
  
  check_grammar_answer: ->
    
    @clear_grammar_error_state()  
    
    $chosen_radio = $('input[id^=answer_]:checked')
    
    if $chosen_radio.length == 0
      $("#current_point").effect('shake')
    else if @right_answer_exist() && $chosen_radio.data('id') != @current_point().question.right_answer_id
      $chosen_radio.closest('li').css({backgroundColor: 'lightpink'}).effect('shake')
    else
      @display_point @review_tracker.next_point()
  
  clear_grammar_error_state: ->
    $('input[id^=answer_]').closest('li').css({backgroundColor: 'white'})
  
  set_correct_grammar_answer: ->
    
    @clear_grammar_error_state()
    
    $right_answer_radio = $('input[id=answer_' + @current_point().question.right_answer_id + ']')
    $right_answer_radio.prop('checked', true)
    $right_answer_radio.closest('li').css({backgroundColor: 'lightgreen'})
    
  right_answer_exist: ->
    if $('input[id=answer_' + @current_point().question.right_answer_id + ']').length == 1
      true
    else
      Enetwork.send_error_message("No right answer exist for point #" + @current_point().id)
      false
  
  detect_invalid_current_point: ->
    
    message = ""
    
    current_point = @current_point()
    
    if ! current_point?
      message += "Current point is undefined or null"
    else
      
      if ! current_point.sound?
        message += " no sound."
      
      if ! current_point.main_example?
        message += " no main example."
      else if ! current_point.main_example.sound?
        message += " main example has no sound"
      
      if ! current_point.question?
        message += " no question."
      else
        if current_point.question.answers.length <= 1
          message += " question has less than two answers."        
        if ! current_point.question.right_answer_id?
          message += " question has no specified answer"
        
    if message != ""
      
      message = "Invalid point {id: "  + current_point?.id +  ", content: " + current_point?.content + "}." + message
      
      Enetwork.send_error_message(message)
      
  spelling_empty: ->  $.trim( $('#point_spelling').val() ) == ''
  
  spelling_correct: -> @current_point().content.toLowerCase() == $.trim( $('#point_spelling').val().toLowerCase().replace(/\s+/g,' ') )
  
  show_incorrect_spelling_tip: ->
    
    clearTimeout($('#wrong_answer_tooltip').data('timeout_id')) if $('#wrong_answer_tooltip').data('timeout_id')?
        
    $('#wrong_answer_tooltip').tooltip('show')
    
    $('#wrong_answer_tooltip').data 'timeout_id', setTimeout ->
      $('#wrong_answer_tooltip').tooltip('hide')
    , 2500
    
    
  organize_ui: ->
  
    @resize_display_screen()
    
    @align_review_pane_on_screen()
    
  
  resize_display_screen: ->
    
    top_navbar = $('#top_navbar').height()
    
    bottom_navbar = $('#bottom_navbar').height()
    
    body = $('body').height()
    
    $('#display_screen').css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
    
                              
  clear_display_screen: ->
       
    $("#current_point").html('')
    
    $('#review_pane').hide()
  
                
  start_finish_review: ->
    
    $('#next_point').btn_loading()
    
    $('#remind_btn').hide()
    
    @unbind_window_keyup()
   
    
  stop_finish_review: ->
    
    $('#next_point').btn_normal()
    
    $('#remind_btn').show()
    
            
  register_sounds: ->
  
    return if @no_points()
    
    @sound_handler.register( @points() )
    
                   
  update_sound_registering_percent: (percent) -> $('#progress_indicator').css(width: percent + "%")
  
  
  all_sound_registered: -> @hide_progress_bar()
  
  
  show_progress_bar: -> $("#progress_indicator").css(width: '2%'); $("#progress_bar").show()
  
  
  hide_progress_bar: -> setTimeout( ( -> $("#progress_bar").hide() ), 500 )    
  
  
  display_level: (around_levels, score) ->
    
    previous_level = around_levels[0]
    current_level = around_levels[1]
    next_level = around_levels[2]
    
    @display_current_level_image(current_level)
    
    @display_current_level_progress(previous_level, current_level, score)
    
    @display_next_level_image(next_level)
  
  
  display_current_level_image: (current_level) ->
    
    $img = $("<img>").attr('src', current_level.image.tiny.url)
    
    $("#current_level").empty().append($img)
  
  
  display_current_level_progress: (previous_level, current_level, score) ->
    
    progress_percent = 0
    
    if(!previous_level?) #current level is the lowest level
      progress_percent = (score/current_level.highest_score)*100
    
    else
      current_level_score = current_level.highest_score - previous_level.highest_score
      score_gained_in_current_level = score- previous_level.highest_score
      progress_percent = (score_gained_in_current_level/current_level_score)*100
                
    progress_percent = 99 if progress_percent > 100 #current score exceeds the highest score of the highest level
        
    $progress = $("<div>").css({width: progress_percent + '%'})
    $("#level_progress").empty().append($progress)
  
  
  display_next_level_image: (next_level) ->
    
    if next_level?
      $img = $("<img>").attr('src', next_level.image.tiny.url)
      $("#next_level").empty().append($img)
    else #current level is the highest level
      $("#next_level").hide()
    
    
  display_point:(point) ->
        
    $("#current_point").attr('data-id', point.id)      
    
    @draw_point_on_screen @point_content_to_show(point)
    
    setTimeout (-> $("#point_spelling").focus() ), 10 if @current_phase == 'spelling'
      
      
  play_sound: -> @sound_handler.play( @current_point(), @current_phase != 'spelling' )
  
  
  draw_point_on_screen: (point_content)->
    
    $('#reminded_content').html('').hide()
        
    $("#current_point").html(point_content)
    
    $("#current_point input[type=radio]").on 'keyup keydown keypress', (event) -> event.preventDefault()
      
    @align_review_pane_on_screen()
    
  
  align_review_pane_on_screen: -> $("#review_pane").css('margin-top', ( $("#display_screen").height() - $("#review_pane").height() )/2  )
  
  
  point_content_to_show: (point) ->
    
    if @current_phase == 'spelling'
      (if point.point_type? then "<mall><em>" + point.point_type + "</em></small>. " else "") + point.meaning
    else if @current_phase == 'grammar'
      html = "<div>" + point.question.content + "</div>"
      html += "<ul class='list-group'>"
      for answer in point.question.answers
        html += "<li class='list-group-item'>"
        html += "<input type='radio' data-id='" + answer.id + "' id = 'answer_" + answer.id + "' name='question_" + point.question.id + "_answer' />"
        html += " <label for='answer_" + answer.id + "'>" + answer.content + "</label>"
        html += "</li>"
      html += "</ul>"
      html += "<div class='lesson-link-container'>"
      if point.main_example?.grammar_point?.lesson_id?
        html += "<a target='_blank' href='/lessons/" + point.main_example.grammar_point.lesson_id + "'>Xem bài học</a>"
      html += "</div>"
    else if @current_phase == 'speaking'
      point.main_example.meaning
      
        
  current_point: -> @review_tracker.current_point()
  
  
  no_points: -> ! @review_tracker? || @points().length == 0
        
  
  points: -> @review_tracker.points
      
      
class TeaserUpdater
  
  constructor: ->
    
    $('#teaserSubmitButton').on 'click', =>
      
      $('#teasersModal').modal('hide')
      
      @submit()
    
  show: (friend_names, action_id, after_show_callback, before_hide_callback)->
    
    if before_hide_callback?
      
      $('#teasersModal').off('hide.bs.modal').on('hide.bs.modal', before_hide_callback)
    
    $('#friendNames').html(friend_names.join(','))
  
    $('#actionId').val(action_id)
  
    $('#teasersModal').modal('show')
    
    after_show_callback() if after_show_callback?
  
  submit: ->
    
    update_teaser_path = window.update_teaser_path.replace( '(action_id)', $('#actionId').val() )
                                                         
    teaser_id = $("input[name=selected_teaser_id]:checked").val()
  
    $.postJSON( update_teaser_path, teaser_id: teaser_id )
    

class LevelShower

  constructor: ->
    
    $('#newLevelDismissButton').on 'click', =>
      
      $('#newLevelModal').modal('hide')
      
  
  show: (level, after_show_callback, before_hide_callback) ->
    
    if before_hide_callback?
      
      $('#newLevelModal').off('hide.bs.modal').on('hide.bs.modal', before_hide_callback)
    
    $("#newLevelImage").attr('src', level.image.large.url )
          
    $('#newLevelModal').modal('show')
    
    after_show_callback() if after_show_callback?
                