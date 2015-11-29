'use strict'

$ = jQuery

class @Enetwork

  @log:(content) ->
    
    $.ajax
      url: 'logs'
      type: 'post'
      dataType: "json"
      data: {log_content: content}
      async: false
    .error (jqXHR, textStatus, errorThrown)->      
      console.log('Unable to log to server. The following is jqXHR object:')
      console.log(jqXHR)
  
  @send_error_message: (message, script_url, line_number) ->
    
    $.ajax
      url: '/logs/log_javascript_error'
      type: 'post'
      dataType: "json"
      async: true
      data: {message: message, script_url: script_url, line_number: line_number, page_url: window.location.href}

    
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
    
  window.onerror = (message, script_url, line_number) ->
    
    Enetwork.send_error_message(message, script_url, line_number)
    
    false