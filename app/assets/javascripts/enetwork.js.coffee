'use strict'

$ = jQuery

#class @Enetwork
  
  #@show_loading: ->  $('#ajax_loader').show()
  #  
  #    
  #@hide_loading: ->  $('#ajax_loader').hide()
    
  
  #@position_ajax_loader: (event) ->
  #
  #  $('#ajax_loader').css
  #              
  #    top: event.pageY - $('#ajax_loader').height()
  #    
  #    left: event.pageX - $('#ajax_loader').width()
    
    

class @jQuery extends jQuery

  @postJSON: ( url, data, options = {}) ->
  
    jQuery.ajaxJSON( url, data, $.extend( options, { type: 'post' } ) )
    
      
  @getJSON: ( url, data, options = {} ) ->       
    
    jQuery.ajaxJSON( url, data, $.extend( options, { type: 'get' } ) )
    
    
  @ajaxJSON: ( url, data, options = {} ) ->
    
    jQuery.ajax (
    
      $.extend options,
      
        url: url        
        
        dataType: "json"
        
        data: data
    )
    
               
#$ ->
#   
#  $(document).bind 'mousemove.loading', (event)->
#    
#    Enetwork.position_ajax_loader(event)
#  
#
#  $(document).ajaxStart ->      
#    
#    $('body').removeClass('ajax-completed')
#    
#    Enetwork.show_loading()
#    
#  .ajaxStop ->     
#  
#    $('body').addClass('ajax-completed')
#  
#    Enetwork.hide_loading()
#  
#  