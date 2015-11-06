'use strict'

$ = jQuery 

$ ->
   
  reviewer = new Reviewer()
  reviewer.init_review(points)

    
class Reviewer
  
  review_tracker: null
  
  sound_handler: null
    
  modes: ['spelling', 'speaking'] #listening
    
  current_mode: null

  constructor: ->
    
    @current_mode = @modes[0]
    
    @sound_handler = new SoundHandler
    
      sound_path: sound_path  
      
      onregistering: (percent) => @update_sound_registering_percent(percent)
      
      onregistered: => @all_sound_registered()
                
    $('#next_point').on 'click',      => @move_on_to_next_point()
    
    $('#remind_btn').on 'click',      => @remind_point()
        
    $(window).on 'resize',            => @organize_ui()
    
    .on 'load',              => @organize_ui()
      
    $('#remind_btn, #next_point').tooltip()
        
    initializeBeloved()
  
  
  init_review: (points) ->
        
    @review_tracker = new ReviewTracker(points, => @change_mode() )
    
    @register_sounds() 
    
    @organize_ui()
          
    @display_point @current_point()
    
    @bind_window_keyup()
    
    $('#review_pane').css('display', 'inline-block')
    
    @display_level(around_levels, current_score)
    
  
  finish_review: =>
  
    return if @no_points()
    
    @start_finish_review()      
    
    $.postJSON( process_review_path, reminded_times: @review_tracker.reminded_times() )
    
    .success (response) =>
                  
      $("#due_points").html(' ' + response.due_points)
      
      if response.due_points > 0              
        
        @init_review response.points
        
        @stop_finish_review()
        
      else #no more points to review              
                
        setCompliment(response.compliment?.content)
      
        @show_beloved()
        
        $('#next_point').css(visibility: 'hidden')
      
      if response.process_review_result.level_changed != 0
        
        window.around_levels = response.around_levels 
      
      @display_level(window.around_levels, response.score)
      
                                        
  change_mode: ->
    
    @current_mode = @next_mode()
        
    if @is_current_mode_first_mode()
      @clear_display_screen()
      @finish_review()
    
    $('.mode').hide()
    $('.' + @current_mode).show()
  
  next_mode: -> if @modes[@modes.indexOf(@current_mode) + 1]? then @modes[@modes.indexOf(@current_mode) + 1] else @modes[0]
  
  is_current_mode_first_mode: -> @current_mode == @modes[0]
  
  bind_window_keyup: ->
    
    $(window).on 'keyup.enetwork', (event) =>
      
      if event.which == 38  #arrow up
        $('#remind_btn').click()       
      else if event.which == 39 ||  event.which == 13 #arrow right or Enter
        $("#next_point").click()
        
  unbind_window_keyup: -> $(window).off('keyup.enetwork')   
    
  remind_point: ->
    
    if @current_mode == 'spelling'
      pronunciation = if @current_point().pronunciation then " /" + @current_point().pronunciation + "/" else ""
      $('#reminded_content').html( @split_content(@current_point()) + pronunciation ).show()
      @review_tracker.record_reminding()
    else
      $('#reminded_content').html( @current_point().main_example.content ).show()    
    
    @play_sound()
    
    
  split_content: (point)-> if point.split_content then point.split_content else point.content
  
  move_on_to_next_point: ->
    
    if @current_mode == 'spelling'
      @check_spelling()
    else
      @play_sound()
      @display_point @review_tracker.next_point()
         
  check_spelling: ->
    
    if @spelling_empty() || @spelling_correct() 
      
      @play_sound()
      @display_point @review_tracker.next_point()
      
    else
      
      @show_incorrect_spelling_tip()
      
    $('#point_spelling').val('')
    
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
    
    $('#beloved').hide()
  
                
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
    
    $img = $("<img>").attr('src', '/assets/levels/' + current_level.image)
    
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
      $img = $("<img>").attr('src', '/assets/levels/' + next_level.image)
      $("#next_level").empty().append($img)
    else #current level is the highest level
      $("#next_level").hide()
    
    
  display_point:(point) ->
        
    $("#current_point").attr('data-id', point.id)      
    
    @draw_point_on_screen @point_content_to_show(point)
    
    setTimeout (-> $("#point_spelling").focus() ), 10 if @current_mode == 'spelling'
      
      
  play_sound: -> @sound_handler.play( @current_point(), @current_mode != 'spelling' )
  
  
  draw_point_on_screen: (point_content)->
    
    $('#reminded_content').html('').hide()
        
    $("#current_point").html(point_content)
    
    @align_review_pane_on_screen()
    
  
  align_review_pane_on_screen: -> $("#review_pane").css('margin-top', ( $("#display_screen").height() - $("#review_pane").height() )/2  )
  
  
  point_content_to_show: (point) ->
    
    if @current_mode == 'spelling'
      (if point.point_type? then "<mall><em>" + point.point_type + "</em></small>. " else "") + point.meaning
    else if @current_mode == 'speaking'
      point.main_example.meaning
      
        
  current_point: -> @review_tracker.current_point()
  
  
  no_points: -> ! @review_tracker? || @points().length == 0
        
  
  points: -> @review_tracker.points
      
      
  show_beloved: -> $('#beloved').show()
  
  
  hide_beloved: -> $('#beloved').hide()
  
    