#= require 'jquery.powertip/jquery.powertip'

'use strict'

$ = jQuery 

$ ->  
   
  grammar_point_id = window.location.hash.substr(1)
  
  $('#grammar_point_' + grammar_point_id).css(border: 'green 2px solid', padding: '5px') if grammar_point_id?
  
  $('.translator').each -> $('<div>').addClass('mark').appendTo($(this))    
  
  $('.translator').each ->
    $('<div>').addClass('tooltip-trigger').attr('title', $(this).attr('title')).appendTo $(this);
    $(this).attr('title', '')
  
  $('.translator .tooltip-trigger').powerTip placement: 'nw-alt', fadeInTime: 0, offset: 8, smartPlacement: true  
    