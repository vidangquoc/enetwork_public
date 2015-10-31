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
      
        
    $('#start_review').on 'click',    => @load_points()
        
    $('#next_point').on 'click',      => @move_on_to_next_point()
    
    $('#remind_btn').on 'click',      => @remind_point()
        
    $(window).on 'resize',            => @organize_ui()
    
    .on 'load',              => @organize_ui()
    
    .on 'keyup',             (event) =>
      
      if event.which == 38  #arrow up
        $('#remind_btn').click()       
      else if event.which == 39 ||  event.which == 13 #arrow right or Enter
        $("#next_point").click()
            
    $('#remind_btn, #next_point').tooltip()
       
    initializeBeloved()
    
  change_mode: ->
    
    @current_mode = @next_mode()
        
    if @is_current_mode_first_mode()
      @clear_display_screen()
      @finish_review()
    
    $('.mode').hide()
    $('.' + @current_mode).show()
  
  next_mode: -> if @modes[@modes.indexOf(@current_mode) + 1]? then @modes[@modes.indexOf(@current_mode) + 1] else @modes[0]
  
  is_current_mode_first_mode: -> @current_mode == @modes[0]
    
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
  
  load_points: ->
     
    load = ( if @points.length != 0 && !@already_reviewed_confirmation() then false else true )
        
    if load
      
      @loading_start()
      
      $.postJSON( points_review_path, $('#review_form').serialize() )
      
      .success (response) =>
        
        @loading_end()        
      
        @init_review(response)      
                
      .error =>
        
        @loading_end()
        
        Enetwork.showMessage('There is some error!')
        
  
  loading_start: -> $('#start_review').btn_loading()
            
  loading_end: -> $('#start_review').btn_normal()
  
  
  organize_ui: ->
  
    @resize_display_screen()
    
    @align_review_pane_on_screen()
    
  
  resize_display_screen: ->
    
    top_navbar = $('#top_navbar').height()
    
    bottom_navbar = $('#bottom_navbar').height()
    
    body = $('body').height()
    
    $('#display_screen').css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
          
  
  document_clicked: (event) ->
        
    if ! $(event.target).is("#review_form_container, #review_form_container *")
    
      $(document).off("click.enetwork", @document_clicked)
      
      $('#review_form_container').hide()
      
          
  init_review: (points) ->
        
    @review_tracker = new ReviewTracker(points, => @change_mode() )
    
    @register_sounds()      
    
    @organize_ui()
          
    @display_point @current_point()
    
    $('#review_pane').css('display', 'inline-block')
        
        
  clear_display_screen: ->
       
    $("#current_point").html('')
    
    $('#review_pane').hide()
    
    $('#beloved').hide()
        
        
  start_finish_review: ->
    
    $('#next_point').btn_loading()
    
    $('#remind_btn').hide()
  
  
  stop_finish_review: ->
    
    $('#next_point').btn_normal()
    
    $('#remind_btn').show()
    
       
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

                  
  register_sounds: ->
  
    return if @no_points()
    
    @sound_handler.register( @points() )
    
                   
  update_sound_registering_percent: (percent) -> $('#progress_indicator').css(width: percent + "%")
  
  
  all_sound_registered: -> @hide_progress_bar()
  
  
  show_progress_bar: -> $("#progress_indicator").css(width: '2%'); $("#progress_bar").show()
  
  
  hide_progress_bar: -> setTimeout( ( -> $("#progress_bar").hide() ), 500 )    
    
    
  display_point:(point) ->
        
    $("#current_point").attr('data-id', point.id)      
    
    @draw_point_on_screen @point_content_to_show(point)    
      
      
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
  
    