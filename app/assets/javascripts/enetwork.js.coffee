'use strict'

$ = jQuery

class @Enetwork
    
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

$.fn.btn_loading = -> $(this).addClass('icon-spinner').attr('disabled', true)
  
$.fn.btn_normal = -> $(this).removeClass('icon-spinner').attr('disabled', false)
            
$ ->
  
  $(document).ajaxStart -> $('body').removeClass('ajax-completed')
    
  $(document).ajaxStop -> $('body').addClass('ajax-completed')
    
  