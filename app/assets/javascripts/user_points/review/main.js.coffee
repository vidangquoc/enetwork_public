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
    
    $('#review_mode').change        => @list_points()
    
    $('#learn_by_example').change   => @list_points()
    
    $('#number_of_points').keyup    -> $('#number_of_points').val $('#number_of_points').val().replace(/[^0-9]+/,'')
    
    $(window).resize                => @organize_ui()
    
                                  
  load_points: ->
     
    #load = ( if @points.length != 0 && !@already_reviewed_confirmation() then false else true )
    load = true
        
    if load
      
      #@show_progress_bar()     
      
      $.postJSON( points_review_path, $('#review_form').serialize() )
      
      .success (response) =>
      
        @init_review(response)
        
      .error ->
        
         Enetwork.showMessage('There is some error!')                
  
  
  organize_ui: ->
  
    top_navbar = $('#top_navbar').height()
    
    bottom_navbar = $('#bottom_navbar').height()
    
    body = $('body').height()
    
    $('#points, #display_screen').css( height: body - (top_navbar + bottom_navbar) - 10, marginTop: top_navbar + 5 )
    
    @align_text_on_screen()
  
  init_review: (points) ->
    
    @reset()
            
    @review_tracker = new ReviewTracker(points)
    
    @register_sounds()
    
    @list_points()
  
  
  disable_elements: ->
  
    #$('#review_mode, #finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', true)
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', true)
    
  
  enable_elements: ->
    
    $('#finish_review, #previous_point, #next_point, #remind, #listen_sound').attr('disabled', false)    
  
  
  reset: ->
  
    @review_tracker = null
    
    $("#points").empty()
    
    $("#current_point").text('')
    #buttonAlreadyLearnt.Enabled = false;
    #@IncreaseInstructionImplementTimes("review_memorized_confirm");
          
          
  finish_review: ->
  
    return if @no_points()
    
    @update_reviewed_times()
    
    @reset()
  
  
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
      
    $("#points").empty()
       
    for point in @points()
  
      $("#points").append("<div id='point_" + point.id + "' class='reviewed_point' data-id = '" + point.id +  "' >" + @point_content_to_show(point) + "</div>")
        
    @display_point @review_tracker.current_point(), false
    
    @set_background_for_points()
    
    @enable_elements()
  
  
  display_next_point: ->
  
    return if @no_points()
    
    @display_point @review_tracker.next_point()
    
    @set_background_for_points()
    #@IncreaseInstructionImplementTimes("review_next_point");
  
  
  display_previous_point: ->
  
    return if @no_points()
    
    @display_point @review_tracker.previous_point()
    #@IncreaseInstructionImplementTimes("review_previous_point");
  
  
  display_point:(point, play_sound = true) ->    
    #@SlideStarted = true;
    #@EnglishWordShown = false;
    #@ExampleBeingShown = false;
    $("#current_point").attr('data-id', point.id)      
    
    @draw_point_on_screen @point_content_to_show(point)
    
    @scroll_list_to point
    
    @highlight_point point
    
    @play_sound() if @en_to_vi() && play_sound
  
  
  scroll_list_to: (point) -> $('#points').scrollTo '#point_' + point.id     
  
     
  listen_current_point_sound: ->
  
    return if @no_points()
    
    @play_sound()
    
    @review_tracker.record_reminding() if @vi_to_en()
  
  
  highlight_point: (point)->
  
    $('.highlighted_point').removeClass('highlighted_point')
    
    $('#point_' + point.id).addClass('highlighted_point')
  
  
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
    
    #remind_title = if @en_to_vi()
    #
    #                 @current_point().content
    #                 
    #               else
    #               
    #                 @current_point().meaning
              
    "<span id = 'remind_title' >" + @current_point().content + "</span>"
    
    
  remind_content: ->
  
    return '' if @no_points()
    
    #remind_content = if @en_to_vi()
    #
    #                   @current_point().meaning
    #                   
    #                 else
    #                 
    #                   @current_point().content
              
    "<span id = 'remind_content' >" + @current_point().meaning + "</span>"
  
  
  remind: ->
  
    return if @no_points()
    
    $("#remind").popover('toggle')
    
    #@ShowWordExample(point);
    @review_tracker.record_reminding()
    #string instruction = @CurrentReviewMode == ReviewMode.EnToVi ? "review_view_meaning" : "review_view_point";
    #@get_example()
    @display_example( @current_point().main_example )
  
  
  no_points: ->
  
    ! @review_tracker? || @points().length == 0
  
  
  update_reviewed_times: ->      
    
    $.postJSON( process_review_path, reminded_times: @review_tracker.reminded_times() )
    
    .success (response) ->
    
      Enetwork.showMessage(response.message)
    
    .error ->
      
      Enetwork.showMessage('There is some error!')  
  
  
  set_background_for_points:  ->     
    
    for point in @points()
    
      $("#point_" + point.id).removeClass('active_point').removeClass('inactive_point')
      
      if point.id in @review_tracker.active_ids()
      
        $("#point_" + point.id).addClass('active_point')
        
      else
      
        $("#point_" + point.id).addClass('inactive_point')
    
    
  vi_to_en: -> $('#review_mode').val() == review_modes.vi_en.toString()
    
                                               
  en_to_vi: -> $('#review_mode').val() == review_modes.en_vi.toString()
  
  
  learn_by_example: -> $('#learn_by_example').is(':checked')
  
  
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
    