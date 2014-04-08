'use strict'

$ = jQuery 

$ ->
   
  new Reviewer()

    
class Reviewer
  
  review_tracker: null
  
  sound_handler: null
  
  examples: {}
      
  constructor: ->
    
    @sound_handler = new SoundHandler
    
      sound_path: sound_path  
      
      onregistering: (percent) => @update_sound_registering_percent(percent)
      
      onregistered: => @all_sound_registered()
      
        
    $('#start_review').click    => @load_points()
    
    $('#next_point').click      => @display_next_point()
    
    $('#previous_point').click  => @display_previous_point()
    
    $('#listen_sound').click    => @listen_current_point_sound()
    
    $('#finish_review').click   => @finish_review()
    
    $('#remind').popover
    
      title:   => @remind_title()
      
      content: => @remind_content()
      
      trigger: 'manual'
      
      placement: 'top'
      
      html: true
      
    $('#remind').click              => @remind()
    
    $('#remind').mouseout           -> $(this).popover('hide')
    
    $('.review_mode').change        => @list_points()
    
    #$('#learn_by_example').change   => @list_points()
    
    $('#number_of_points').keyup    -> $('#number_of_points').val $('#number_of_points').val().replace(/[^0-9]+/,'')
    
    $(window).resize                => @organize_ui()
    
    $(window).load                  => @organize_ui(); @maximize_review_form()
    
    #$('#learn_by_example').change   -> $(this).prev('span').toggleClass('icon-ok-sign', $(this).is(':checked') )
    
    $('input[name=review_mode]').change ->
        
      $('input[name=review_mode]').each ->
        
        $(this).closest('label').toggleClass('active', $(this).is(':checked') )
        
        $(this).prev('span').toggleClass('icon-eye-open', $(this).is(':checked') )
               
    $('#review_options_trigger').click (event)=>
      
      event.stopPropagation()
      
      $('#review_form_container').show()
      
      $(document).on('click.enetwork', @document_clicked)
    
                                  
  load_points: ->
     
    #load = ( if @points.length != 0 && !@already_reviewed_confirmation() then false else true )
    load = true
        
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
    
    @center_review_form()
        
    @align_text_on_screen()
    
  
  resize_display_screen: ->
    
    top_navbar = $('#top_navbar').height()
    
    bottom_navbar = $('#bottom_navbar').height()
    
    body = $('body').height()
    
    $('#display_screen').css( height: body - (top_navbar + bottom_navbar) - 6, marginTop: 3 ).show()
    
  
  maximize_review_form: ->    
    
    $('#review_form_container').css('height', '145px')
    
    $('#number_of_points, #start_review').closest('.input-group').show()
    
    $('#review_options_trigger').hide()
    
    $('#review_form_container').data('maximized', true).show()
    
    @center_review_form()
    
               
  minimize_review_form: ->
     
    $('#number_of_points, #start_review').closest('.input-group').hide()
    
    $('#review_form_container').css('height', '52px').css( 'top', 0 ).css( 'right', 0 ).hide()
    
    $('#review_options_trigger').show()
       
    $('#review_form_container').data('maximized', false)
    
  
  center_review_form: ->
    
    if $('#review_form_container').data('maximized') == true
    
      $('#review_form_container').css( 'top', ( $('#display_screen').height() - $('#review_form_container').height() )/2 )
      
      $('#review_form_container').css( 'right', ( $('#display_screen').width() - $('#review_form_container').outerWidth() )/2 )
  
  
  document_clicked: (event) ->
        
    if ! $(event.target).is("#review_form_container, #review_form_container *")
    
      $(document).off("click.enetwork", @document_clicked)
      
      $('#review_form_container').hide()
      
          
  init_review: (points) ->
    
    @reset_display_creen()
            
    @review_tracker = new ReviewTracker(points)
    
    @register_sounds()
    
    @list_points()
  
  
  disable_elements: ->
     
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', true)
    
  
  enable_elements: ->
    
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', false)    
  
  
  reset_display_creen: ->
  
    @review_tracker = null
       
    $("#current_point").text('')
    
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
      
    @play_sound() if @en_to_vi() && play_sound
  
    
  listen_current_point_sound: ->
  
    return if @no_points()
    
    @play_sound()
    
    @review_tracker.record_reminding() if @vi_to_en()
  
    
  play_sound: -> @sound_handler.play( @current_point(), @learn_by_example() )
  
  
  draw_point_on_screen: (point_content)->
  
    $("#current_point").text(point_content)
    
    @align_text_on_screen()
    
  
  align_text_on_screen: -> $("#current_point").css('margin-top', ( $("#display_screen").height() - $("#current_point").height() )/2  )
  
  
  point_content_to_show: (point) ->
    
    if @learn_by_example()
        
      if @en_to_vi()
          if point.main_example? then point.main_example.content else ''
      else
          if point.main_example? then point.main_example.meaning else ''
            
    else
        
      if @en_to_vi() then point.content else point.meaning
  
    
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
    