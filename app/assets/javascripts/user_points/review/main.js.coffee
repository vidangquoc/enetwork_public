'use strict'

$ = jQuery 

$ ->
   
  new Reviewer()

    
class Reviewer
  
  review_tracker: null
  
  sound_handler: null
  
  examples: {}
  
  mode: 'spelling' #listening, speaking
      
  constructor: ->
    
    @sound_handler = new SoundHandler
    
      sound_path: sound_path  
      
      onregistering: (percent) => @update_sound_registering_percent(percent)
      
      onregistered: => @all_sound_registered()
      
        
    $('#start_review').on 'click',    => @load_points()
    
    $('#next_point').on 'click',      => @display_next_point()
    
    $('#next_word').on 'click',       => @check_spelling_correctness()
    
    $('#remind_btn').on 'click',      => @remind_point_spelling()
    
    $('#point_spelling').on 'keyup', (event) => @check_spelling_correctness() if event.which == 13
    
    $('#previous_point').on 'click',  => @display_previous_point()
    
    $('#listen_sound').on 'click',    => @listen_current_point_sound()
    
    $('#finish_review').on 'click',   => @finish_review()
    
    $('#remind').popover
    
      title:   => @remind_title()
      
      content: => @remind_content()
      
      trigger: 'manual'
      
      placement: 'top'
      
      html: true
      
    $('#remind').click              => @remind()
    
    $('#remind').mouseout           -> $(this).popover('hide')
        
    $(window).resize                => @organize_ui()
    
    $(window).load                  => @organize_ui(); @maximize_review_form()    
    
    $('input[name=review_mode]').change =>
      
      $('input[name=review_mode]').each ->
        
        $(this).closest('label').toggleClass('active', $(this).is(':checked') )
        
        $(this).prev('span').toggleClass('icon-eye-open', $(this).is(':checked') )
        
      @list_points()
    
    initializeBeloved()
    
  change_mode: ->
    if @mode == 'spelling'
      @mode = 'listening'
    else if @mode == 'listening'
      @mode = 'speaking'
    else
      alert 'finished'
      
    $('.mode').hide()
    $('.' + @mode).show()
  
  remind_point_spelling: ->
    $('#reminded_content').html( @split_content @review_tracker.current_point() ).show()
    @play_sound()
    @review_tracker.record_reminding()
    
  split_content: (point)-> if point.split_content then point.split_content else point.content
  
  move_on_to_next_point: ->
    if @mode == 'spelling'
      @check_spelling_correctness()
    else if @mode == 'listening'
      @display_point @review_tracker.next_point()
    else
      alert 'Not know what to do'
    
  check_spelling_correctness: ->
    
    #return $('#point_spelling').fadeOut('fast').fadeIn('fast') if $.trim( $('#point_spelling').val() ) == ''
  
    if true #@review_tracker.current_point().content == $.trim( $('#point_spelling').val() )
      
      @display_point @review_tracker.next_point()
      
    else
      
      clearTimeout($('#wrong_answer_tooltip').data('timeout_id')) if $('#wrong_answer_tooltip').data('timeout_id')?
      
      $('#wrong_answer_tooltip').tooltip('show')
      
      $('#wrong_answer_tooltip').data 'timeout_id', setTimeout ->
        $('#wrong_answer_tooltip').tooltip('hide')
      , 2500
    
    $('#point_spelling').val('')
  
  load_points: ->
     
    load = ( if @points.length != 0 && !@already_reviewed_confirmation() then false else true )
        
    if load
      
      #@show_progress_bar()
      @loading_start()
      
      $.postJSON( points_review_path, $('#review_form').serialize() )
      
      .success (response) =>
        
        @loading_end()        
      
        @init_review(response)
        
        @minimize_review_form()
                
      .error ->
        
        @loading_end()
        
        Enetwork.showMessage('There is some error!')
        
  
  loading_start: -> $('#start_review').btn_loading()
    
        
  loading_end: -> $('#start_review').btn_normal()
  
  
  organize_ui: ->
  
    @resize_display_screen()
    
    @align_text_on_screen()
    
  
  resize_display_screen: ->
    
    top_navbar = $('#top_navbar').height()
    
    bottom_navbar = $('#bottom_navbar').height()
    
    body = $('body').height()
    
    $('#display_screen').css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
    
  
  maximize_review_form: ->
    
    $('#review_form').show()
    $('#control_buttons').hide()
    $('#beloved').hide()
        
  minimize_review_form: ->
    
    
    $('#review_form').hide()
    $('#control_buttons').show()  
          
  
  document_clicked: (event) ->
        
    if ! $(event.target).is("#review_form_container, #review_form_container *")
    
      $(document).off("click.enetwork", @document_clicked)
      
      $('#review_form_container').hide()
      
          
  init_review: (points) ->
    
    @reset_display_creen()
            
    @review_tracker = new ReviewTracker(points, => @change_mode() )
    
    @register_sounds()
    
    @list_points()
  
  
  disable_elements: ->
     
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', true)
    
  
  enable_elements: ->
    
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', false)    
  
  
  reset_display_creen: ->
  
    @review_tracker = null
       
    $("#current_point").html('')
    
    @maximize_review_form()
   
    #@IncreaseInstructionImplementTimes("review_memorized_confirm");
          
          
  finish_review: ->
  
    return if @no_points()
    
    @update_reviewed_times()
    
    @reset_display_creen()
    
  
  register_sounds: ->
  
    return if @no_points()
    
    @sound_handler.register( @points() )
    
                   
  update_sound_registering_percent: (percent) -> $('#progress_indicator').css(width: percent + "%")
  
  
  all_sound_registered: -> @hide_progress_bar()
  
  
  show_progress_bar: -> $("#progress_indicator").css(width: '2%'); $("#progress_bar").show()
  
  
  hide_progress_bar: -> setTimeout( ( -> $("#progress_bar").hide() ), 500 )    
    
  
  list_points: ->
  
    return if @no_points()
    
    @organize_ui()
          
    @display_point @review_tracker.current_point(), false
    
    @set_background_for_points()
    
    @enable_elements()
  
  
  display_next_point: ->
  
    return if @no_points()
    
    @display_point @review_tracker.next_point()
    
    @set_background_for_points()    
  
  
  display_previous_point: ->
  
    return if @no_points()
    
    @display_point @review_tracker.previous_point()    
  
  
  display_point:(point, play_sound = true) ->    
    
    $("#current_point").attr('data-id', point.id)      
    
    @draw_point_on_screen @point_content_to_show(point)
    
    @play_sound() #if @mode == 'listening'
      
    #@play_sound() if @en_to_vi() && play_sound      
  
    
  listen_current_point_sound: ->
  
    return if @no_points()
    
    @play_sound()      
    
    @review_tracker.record_reminding() if @vi_to_en()
  
    
  play_sound: -> @sound_handler.play( @current_point(), true )
  
  
  draw_point_on_screen: (point_content)->
    
    $('#reminded_content').html('').hide()
        
    $("#current_point").html(point_content)
    
    @align_text_on_screen()
    
  
  align_text_on_screen: -> #$("#current_point").css('top', ( $("#display_screen").height() - $("#current_point").height() )/2  )
    $("#review_pane").css('margin-top', ( $("#display_screen").height() - $("#review_pane").height() )/2  )
  
  
  point_content_to_show: (point) ->
    
    if @mode == 'spelling'
      point.meaning
    else
      "I don't know"
    
    #if @learn_by_example()
    #    
    #  if @en_to_vi()
    #      if point.main_example? then point.main_example.content else ''
    #  else
    #      if point.main_example? then point.main_example.meaning else ''
    #        
    #else
    #    
    #  if @en_to_vi() then point.content else point.meaning
  
    
  current_point: -> @review_tracker.current_point()
  
  
  remind_title: ->
  
    return '' if @no_points()    
              
    "<span id = 'remind_title' >" + @current_point().content + "</span>"
    
    
  remind_content: ->
  
    return '' if @no_points()
       
    "<span id = 'remind_content' >" + @current_point().meaning + "</span>"
  
  
  remind: ->
  
    return if @no_points()
    
    $("#remind").popover('toggle')
        
    @review_tracker.record_reminding()
    #string instruction = @CurrentReviewMode == ReviewMode.EnToVi ? "review_view_meaning" : "review_view_point";
    #@get_example()
    @display_example( @current_point().main_example )
  
  
  no_points: ->
  
    ! @review_tracker? || @points().length == 0
  
  
  update_reviewed_times: ->
    
    $.postJSON( process_review_path, reminded_times: @review_tracker.reminded_times() )
    
    .success (response) =>
         
      $("#due_points").html(' ' + response.due_points)
      
      setCompliment(response.compliment?.content)
      
      @show_beloved()
    
    .error ->
      
      Enetwork.showMessage('Lỗi! Hãy xác nhận lại.')
  
  
  set_background_for_points:  ->
    
    for point in @points()
    
      $("#point_" + point.id).removeClass('active_point').removeClass('inactive_point')
      
      if point.id in @review_tracker.active_ids()
      
        $("#point_" + point.id).addClass('active_point')
        
      else
      
        $("#point_" + point.id).addClass('inactive_point')
    
    
  vi_to_en: -> $('#review_mode_vi_en').is(':checked')
    
                                               
  en_to_vi: -> $('#review_mode_en_vi').is(':checked')
  
    
  learn_by_example: -> true #$('#learn_by_example').is(':checked')
  
  
  points: -> @review_tracker.points
  
  
  #get_example: ->
  #
  #  if @example_in_cache @current_point().id
  #  
  #    @display_example( @example_from_cache( @current_point().id ) )
  #    
  #  else
  #  
  #    $.getJSON( point_example_path.replace( "(point_id)", @current_point().id ), null, global: false )
  #    
  #    .success (response) =>
  #            
  #      @cache_example(response)
  #    
  #      @display_example(response)
  #      
  #
  #cache_example: (example) -> @examples[example.point_id] = example
  #
  #  
  #example_from_cache: (point_id) -> @examples[point_id.toString()]
  #
  #  
  #example_in_cache: (point_id) -> point_id of @examples
  
    
  display_example: (example) -> $("#current_point").html(example.content + '<br/>=> &nbsp;' + example.meaning)
  
  show_beloved: -> $('#beloved').show()
  
  hide_beloved: -> $('#beloved').hide()
    