#= require 'jquery.powertip/jquery.powertip'

'use strict'

$ = jQuery 

$ ->  
   
  grammar_point_id = window.location.hash.substr(1)
  
  $('#grammar_point_' + grammar_point_id).css(border: 'green 2px solid', padding: '5px') if grammar_point_id?
  
  $('.tool-tip, .vi-tip').popover trigger: 'hover click'
  
  $('.translator').each -> $mark = $('<div>').addClass('mark').appendTo($(this))    
  
  $('.translator').each ->
    
    $trigger = $('<div>').addClass('tooltip-trigger').attr('title', $(this).attr('title') );
    $(this).attr('title', '')
    
    font_size = parseInt($(this).css('font-size'), 10)
    width = if $(this).width() < 2*font_size then 2*font_size else $(this).width();
    $trigger.css(width: width).appendTo $(this)
  
  $('.translator .tooltip-trigger').powerTip placement: 'nw-alt', fadeInTime: 0, offset: 8, smartPlacement: true  
    